;; last-watered-timestamp-eraser.clar
;; Conveniently loses records of 6-week watering gaps
;; A compassionate blockchain solution for plant care amnesia

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-timestamp (err u103))
(define-constant err-cannot-erase (err u104))
(define-constant err-unauthorized (err u105))

;; Define the therapeutic erasure threshold (6 weeks in seconds)
(define-constant erasure-threshold u3628800)

;; Data Variables
(define-data-var total-plants-tracked uint u0)
(define-data-var total-timestamps-erased uint u0)
(define-data-var guilt-relief-score uint u0)

;; Data Maps
(define-map plant-records
  { plant-id: uint }
  {
    owner: principal,
    plant-name: (string-ascii 50),
    last-watered: uint,
    creation-time: uint,
    erasure-count: uint,
    is-active: bool
  }
)

(define-map user-statistics
  { user: principal }
  {
    total-plants: uint,
    total-erasures: uint,
    guilt-free-score: uint,
    last-interaction: uint
  }
)

(define-map erasure-history
  { plant-id: uint, erasure-id: uint }
  {
    previous-timestamp: uint,
    erased-at: uint,
    reason: (string-ascii 100)
  }
)

;; Private Functions

(define-private (increment-plant-count)
  (begin
    (var-set total-plants-tracked (+ (var-get total-plants-tracked) u1))
    (var-get total-plants-tracked)
  )
)

(define-private (increment-erasure-count)
  (begin
    (var-set total-timestamps-erased (+ (var-get total-timestamps-erased) u1))
    (var-get total-timestamps-erased)
  )
)

(define-private (calculate-guilt-relief (gap uint))
  (if (>= gap erasure-threshold)
    (/ gap u86400) ;; Days of neglect
    u1
  )
)

(define-private (update-user-stats (user principal) (erasure-relief uint) (current-height uint))
  (let
    (
      (current-stats (default-to
        { total-plants: u0, total-erasures: u0, guilt-free-score: u0, last-interaction: u0 }
        (map-get? user-statistics { user: user })
      ))
    )
    (map-set user-statistics
      { user: user }
      {
        total-plants: (get total-plants current-stats),
        total-erasures: (+ (get total-erasures current-stats) u1),
        guilt-free-score: (+ (get guilt-free-score current-stats) erasure-relief),
        last-interaction: current-height
      }
    )
  )
)

;; Public Functions

(define-public (register-plant (plant-id uint) (plant-name (string-ascii 50)))
  (let
    (
      (current-time stacks-block-height)
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? plant-records { plant-id: plant-id })) err-already-exists)
    
    (map-set plant-records
      { plant-id: plant-id }
      {
        owner: caller,
        plant-name: plant-name,
        last-watered: current-time,
        creation-time: current-time,
        erasure-count: u0,
        is-active: true
      }
    )
    
    (let
      (
        (user-stats (default-to
          { total-plants: u0, total-erasures: u0, guilt-free-score: u0, last-interaction: u0 }
          (map-get? user-statistics { user: caller })
        ))
      )
      (map-set user-statistics
        { user: caller }
        {
          total-plants: (+ (get total-plants user-stats) u1),
          total-erasures: (get total-erasures user-stats),
          guilt-free-score: (get guilt-free-score user-stats),
          last-interaction: current-time
        }
      )
    )
    
    (increment-plant-count)
    (ok plant-id)
  )
)

(define-public (update-watering-timestamp (plant-id uint) (new-timestamp uint))
  (let
    (
      (plant-data (unwrap! (map-get? plant-records { plant-id: plant-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq caller (get owner plant-data)) err-unauthorized)
    (asserts! (get is-active plant-data) err-cannot-erase)
    (asserts! (> new-timestamp u0) err-invalid-timestamp)
    
    (map-set plant-records
      { plant-id: plant-id }
      (merge plant-data { last-watered: new-timestamp })
    )
    
    (ok true)
  )
)

(define-public (erase-timestamp (plant-id uint) (reason (string-ascii 100)))
  (let
    (
      (plant-data (unwrap! (map-get? plant-records { plant-id: plant-id }) err-not-found))
      (caller tx-sender)
      (old-timestamp (get last-watered plant-data))
      (current-time stacks-block-height)
      (time-gap (- current-time old-timestamp))
      (guilt-relief (calculate-guilt-relief time-gap))
      (new-erasure-count (+ (get erasure-count plant-data) u1))
    )
    (asserts! (is-eq caller (get owner plant-data)) err-unauthorized)
    (asserts! (get is-active plant-data) err-cannot-erase)
    
    ;; Record the erasure in history
    (map-set erasure-history
      { plant-id: plant-id, erasure-id: (get erasure-count plant-data) }
      {
        previous-timestamp: old-timestamp,
        erased-at: current-time,
        reason: reason
      }
    )
    
    ;; Reset the timestamp to current time (fresh start!)
    (map-set plant-records
      { plant-id: plant-id }
      (merge plant-data {
        last-watered: current-time,
        erasure-count: new-erasure-count
      })
    )
    
    ;; Update user statistics
    (update-user-stats caller guilt-relief current-time)
    
    ;; Increment global counters
    (increment-erasure-count)
    (var-set guilt-relief-score (+ (var-get guilt-relief-score) guilt-relief))
    
    (ok guilt-relief)
  )
)

(define-public (deactivate-plant (plant-id uint))
  (let
    (
      (plant-data (unwrap! (map-get? plant-records { plant-id: plant-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq caller (get owner plant-data)) err-unauthorized)
    
    (map-set plant-records
      { plant-id: plant-id }
      (merge plant-data { is-active: false })
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-plant-record (plant-id uint))
  (ok (map-get? plant-records { plant-id: plant-id }))
)

(define-read-only (get-user-statistics (user principal))
  (ok (map-get? user-statistics { user: user }))
)

(define-read-only (get-erasure-history (plant-id uint) (erasure-id uint))
  (ok (map-get? erasure-history { plant-id: plant-id, erasure-id: erasure-id }))
)

(define-read-only (get-total-plants)
  (ok (var-get total-plants-tracked))
)

(define-read-only (get-total-erasures)
  (ok (var-get total-timestamps-erased))
)

(define-read-only (get-global-guilt-relief)
  (ok (var-get guilt-relief-score))
)

(define-read-only (calculate-neglect-duration (plant-id uint))
  (let
    (
      (plant-data (unwrap! (map-get? plant-records { plant-id: plant-id }) err-not-found))
      (current-time stacks-block-height)
      (last-water (get last-watered plant-data))
    )
    (ok (- current-time last-water))
  )
)

(define-read-only (is-erasure-recommended (plant-id uint))
  (let
    (
      (plant-data (unwrap! (map-get? plant-records { plant-id: plant-id }) err-not-found))
      (current-time stacks-block-height)
      (time-gap (- current-time (get last-watered plant-data)))
    )
    (ok (>= time-gap erasure-threshold))
  )
)

;; title: last-watered-timestamp-eraser
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

