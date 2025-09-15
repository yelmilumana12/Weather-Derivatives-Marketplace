(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-payment (err u102))
(define-constant err-contract-expired (err u103))
(define-constant err-already-settled (err u104))
(define-constant err-unauthorized (err u105))

(define-data-var contract-nonce uint u0)
(define-data-var oracle-address principal tx-sender)

(define-map contracts 
  { contract-id: uint }
  {
    creator: principal,
    weather-type: (string-ascii 32),
    threshold-value: uint,
    payout-amount: uint,
    expiry-block: uint,
    premium: uint,
    is-settled: bool,
    buyer: (optional principal),
    oracle-value: (optional uint)
  }
)

(define-map user-balances
  { user: principal }
  { balance: uint }
)

(define-map oracle-data
  { weather-type: (string-ascii 32), block-target: uint }
  { value: uint, timestamp: uint }
)

(define-private (get-balance (user principal))
  (default-to u0 
    (get balance (map-get? user-balances { user: user }))))

(define-private (set-balance (user principal) (amount uint))
  (map-set user-balances { user: user } { balance: amount }))

(define-private (transfer-internal (from principal) (to principal) (amount uint))
  (let ((from-balance (get-balance from))
        (to-balance (get-balance to)))
    (if (>= from-balance amount)
      (begin
        (set-balance from (- from-balance amount))
        (set-balance to (+ to-balance amount))
        (ok true))
      (err u102))))

(define-public (deposit (amount uint))
  (begin
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (set-balance tx-sender (+ (get-balance tx-sender) amount))
    (ok amount)))

(define-public (withdraw (amount uint))
  (let ((user-balance (get-balance tx-sender)))
    (if (>= user-balance amount)
      (begin
        (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
        (set-balance tx-sender (- user-balance amount))
        (ok amount))
      (err u102))))

(define-public (create-contract 
  (weather-type (string-ascii 32))
  (threshold-value uint)
  (payout-amount uint)
  (duration-blocks uint)
  (premium uint))
  (let ((contract-id (var-get contract-nonce))
        (expiry-block (+ stacks-block-height duration-blocks)))
    (map-set contracts
      { contract-id: contract-id }
      {
        creator: tx-sender,
        weather-type: weather-type,
        threshold-value: threshold-value,
        payout-amount: payout-amount,
        expiry-block: expiry-block,
        premium: premium,
        is-settled: false,
        buyer: none,
        oracle-value: none
      })
    (var-set contract-nonce (+ contract-id u1))
    (ok contract-id)))

(define-public (buy-contract (contract-id uint))
  (let ((contract-data (unwrap! (map-get? contracts { contract-id: contract-id }) (err u101))))
    (if (is-none (get buyer contract-data))
      (if (>= (get-balance tx-sender) (get premium contract-data))
        (begin
          (try! (transfer-internal tx-sender (get creator contract-data) (get premium contract-data)))
          (map-set contracts
            { contract-id: contract-id }
            (merge contract-data { buyer: (some tx-sender) }))
          (ok true))
        (err u102))
      (err u104))))

(define-public (submit-oracle-data 
  (weather-type (string-ascii 32))
  (value uint))
  (if (is-eq tx-sender (var-get oracle-address))
    (begin
      (map-set oracle-data
        { weather-type: weather-type, block-target: stacks-block-height }
        { value: value, timestamp: stacks-block-height })
      (ok true))
    (err u105)))

(define-public (settle-contract (contract-id uint))
  (let ((contract-data (unwrap! (map-get? contracts { contract-id: contract-id }) (err u101)))
        (oracle-value-data (map-get? oracle-data 
          { weather-type: (get weather-type contract-data), 
            block-target: (get expiry-block contract-data) })))
    (if (and 
         (not (get is-settled contract-data))
         (> stacks-block-height (get expiry-block contract-data))
         (is-some (get buyer contract-data))
         (is-some oracle-value-data))
      (let ((oracle-val (get value (unwrap-panic oracle-value-data)))
            (buyer (unwrap-panic (get buyer contract-data))))
        (if (>= oracle-val (get threshold-value contract-data))
          (begin
            (try! (as-contract (stx-transfer? (get payout-amount contract-data) tx-sender buyer)))
            (map-set contracts
              { contract-id: contract-id }
              (merge contract-data { is-settled: true, oracle-value: (some oracle-val) }))
            (ok true))
          (begin
            (map-set contracts
              { contract-id: contract-id }
              (merge contract-data { is-settled: true, oracle-value: (some oracle-val) }))
            (ok false))))
      (err u103))))

(define-public (set-oracle-address (new-oracle principal))
  (if (is-eq tx-sender contract-owner)
    (begin
      (var-set oracle-address new-oracle)
      (ok true))
    (err u100)))

(define-read-only (get-contract (contract-id uint))
  (map-get? contracts { contract-id: contract-id }))

(define-read-only (get-user-balance (user principal))
  (get-balance user))

(define-read-only (get-oracle-data (weather-type (string-ascii 32)) (block-target uint))
  (map-get? oracle-data { weather-type: weather-type, block-target: block-target }))

(define-read-only (get-contract-count)
  (var-get contract-nonce))

(define-read-only (get-oracle-address)
  (var-get oracle-address))
