;; Swiftpay - Seamless Payment Infrastructure
;; A decentralized protocol for efficient payment operations on Stacks

;; Constants
(define-constant contract-creator tx-sender)
(define-constant err-creator-only (err u100))
(define-constant err-order-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-order-locked (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-order-timed-out (err u105))

;; Data Variables
(define-data-var order-sequence uint u0)

;; Order State Types
(define-constant state-active u0)
(define-constant state-confirmed u1)
(define-constant state-nullified u2)

;; Data Maps
(define-map orders
  { order-id: uint }
  {
    beneficiary: principal,
    payer: (optional principal),
    amount: uint,
    description: (string-ascii 256),
    state: uint,
    timestamp: uint,
    timeout: uint,
    confirmed: (optional uint),
    confirmer: (optional principal)
  }
)

(define-map beneficiary-orders
  { beneficiary: principal, order-id: uint }
  { exists: bool }
)

(define-map payer-orders
  { payer: principal, order-id: uint }
  { exists: bool }
)

;; Read-only functions

(define-read-only (retrieve-order (order-id uint))
  (map-get? orders { order-id: order-id })
)

(define-read-only (retrieve-order-sequence)
  (var-get order-sequence)
)

(define-read-only (is-confirmed (order-id uint))
  (match (map-get? orders { order-id: order-id })
    order (is-eq (get state order) state-confirmed)
    false
  )
)

(define-read-only (is-timed-out (order-id uint))
  (match (map-get? orders { order-id: order-id })
    order (> stacks-block-height (get timeout order))
    false
  )
)

;; Public functions

(define-public (place-order 
  (amount uint)
  (description (string-ascii 256))
  (timeout uint)
  (payer (optional principal))
)
  (let
    (
      (order-id (+ (var-get order-sequence) u1))
    )
    (asserts! (> amount u0) err-invalid-params)
    (asserts! (> timeout stacks-block-height) err-invalid-params)
    
    (map-set orders
      { order-id: order-id }
      {
        beneficiary: tx-sender,
        payer: payer,
        amount: amount,
        description: description,
        state: state-active,
        timestamp: stacks-block-height,
        timeout: timeout,
        confirmed: none,
        confirmer: none
      }
    )
    
    (map-set beneficiary-orders
      { beneficiary: tx-sender, order-id: order-id }
      { exists: true }
    )
    
    ;; If payer is specified, add to their order list
    (match payer
      designated-payer (map-set payer-orders
        { payer: designated-payer, order-id: order-id }
        { exists: true }
      )
      true
    )
    
    (var-set order-sequence order-id)
    (ok order-id)
  )
)

(define-public (confirm-order (order-id uint))
  (let
    (
      (order (unwrap! (map-get? orders { order-id: order-id }) err-order-not-found))
      (amount (get amount order))
    )
    ;; Check order is not already confirmed
    (asserts! (is-eq (get state order) state-active) err-order-locked)
    
    ;; Check order is not timed out
    (asserts! (<= stacks-block-height (get timeout order)) err-order-timed-out)
    
    ;; If payer is specified, ensure only they can confirm
    (match (get payer order)
      designated-payer (asserts! (is-eq tx-sender designated-payer) err-access-denied)
      true
    )
    
    ;; Transfer STX from confirmer to beneficiary
    (try! (stx-transfer? amount tx-sender (get beneficiary order)))
    
    ;; Update order state
    (map-set orders
      { order-id: order-id }
      (merge order {
        state: state-confirmed,
        confirmed: (some stacks-block-height),
        confirmer: (some tx-sender)
      })
    )
    
    ;; Add to payer's confirmed orders if not already tracked
    (map-set payer-orders
      { payer: tx-sender, order-id: order-id }
      { exists: true }
    )
    
    (ok true)
  )
)

(define-public (nullify-order (order-id uint))
  (let
    (
      (order (unwrap! (map-get? orders { order-id: order-id }) err-order-not-found))
    )
    ;; Only beneficiary can nullify
    (asserts! (is-eq tx-sender (get beneficiary order)) err-access-denied)
    
    ;; Can only nullify active orders
    (asserts! (is-eq (get state order) state-active) err-order-locked)
    
    ;; Update order state
    (map-set orders
      { order-id: order-id }
      (merge order { state: state-nullified })
    )
    
    (ok true)
  )
)

(define-public (modify-timeout (order-id uint) (new-timeout uint))
  (let
    (
      (order (unwrap! (map-get? orders { order-id: order-id }) err-order-not-found))
    )
    ;; Only beneficiary can modify
    (asserts! (is-eq tx-sender (get beneficiary order)) err-access-denied)
    
    ;; Can only modify active orders
    (asserts! (is-eq (get state order) state-active) err-order-locked)
    
    ;; New timeout must be in the future
    (asserts! (> new-timeout stacks-block-height) err-invalid-params)
    
    ;; Update timeout
    (map-set orders
      { order-id: order-id }
      (merge order { timeout: new-timeout })
    )
    
    (ok true)
  )
)