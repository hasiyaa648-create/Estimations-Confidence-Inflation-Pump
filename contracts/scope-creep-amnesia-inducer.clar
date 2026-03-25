;; Scope Creep Amnesia Inducer
;; Helps you forget about edge cases until day 4 of a 5-day sprint

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-day (err u103))
(define-constant err-invalid-priority (err u104))
(define-constant err-sprint-not-active (err u105))
(define-constant err-unauthorized (err u106))

(define-constant sprint-duration u5)
(define-constant amnesia-trigger-day u4)
(define-constant max-edge-cases u100)

;; Data Variables
(define-data-var current-sprint-id uint u0)
(define-data-var total-edge-cases uint u0)
(define-data-var forgotten-cases-count uint u0)
(define-data-var remembered-cases-count uint u0)

;; Data Maps
(define-map sprints
  uint
  {
    sprint-name: (string-ascii 50),
    start-block: uint,
    current-day: uint,
    is-active: bool,
    owner: principal,
    total-cases: uint,
    forgotten-cases: uint
  }
)

(define-map edge-cases
  uint
  {
    case-id: uint,
    sprint-id: uint,
    description: (string-ascii 200),
    priority: uint,
    discovered-day: uint,
    is-forgotten: bool,
    forgotten-at-day: uint,
    remembered-at-day: uint,
    reporter: principal
  }
)

(define-map sprint-edge-cases
  { sprint-id: uint, case-index: uint }
  uint
)

(define-map user-cases
  { user: principal, case-id: uint }
  bool
)

;; Private Functions
(define-private (is-amnesia-day (current-day uint))
  (>= current-day amnesia-trigger-day)
)

(define-private (get-fibonacci-value (n uint))
  (if (is-eq n u0) u0
  (if (is-eq n u1) u1
  (if (is-eq n u2) u1
  (if (is-eq n u3) u2
  (if (is-eq n u4) u3
  (if (is-eq n u5) u5
  (if (is-eq n u6) u8
  (if (is-eq n u7) u13
  (if (is-eq n u8) u21
  u34
  )))))))))
)

(define-private (inflate-confidence (base-estimate uint) (inflation-factor uint))
  (let
    (
      (fib-value (get-fibonacci-value inflation-factor))
      (inflated (+ base-estimate (* fib-value u2)))
    )
    inflated
  )
)

;; Read-Only Functions
(define-read-only (get-sprint (sprint-id uint))
  (ok (map-get? sprints sprint-id))
)

(define-read-only (get-edge-case (case-id uint))
  (ok (map-get? edge-cases case-id))
)

(define-read-only (get-current-sprint-id)
  (ok (var-get current-sprint-id))
)

(define-read-only (get-total-edge-cases)
  (ok (var-get total-edge-cases))
)

(define-read-only (get-forgotten-cases-count)
  (ok (var-get forgotten-cases-count))
)

(define-read-only (get-remembered-cases-count)
  (ok (var-get remembered-cases-count))
)

(define-read-only (should-forget-cases (sprint-id uint))
  (match (map-get? sprints sprint-id)
    sprint-data
      (ok (is-amnesia-day (get current-day sprint-data)))
    (ok false)
  )
)

(define-read-only (get-sprint-statistics (sprint-id uint))
  (match (map-get? sprints sprint-id)
    sprint-data
      (ok {
        total-cases: (get total-cases sprint-data),
        forgotten-cases: (get forgotten-cases sprint-data),
        current-day: (get current-day sprint-data),
        amnesia-active: (is-amnesia-day (get current-day sprint-data))
      })
    err-not-found
  )
)

(define-read-only (calculate-story-points (estimate uint))
  (ok (inflate-confidence estimate u5))
)

;; Public Functions
(define-public (create-sprint (sprint-name (string-ascii 50)))
  (let
    (
      (new-sprint-id (+ (var-get current-sprint-id) u1))
    )
    (map-set sprints new-sprint-id {
      sprint-name: sprint-name,
      start-block: stacks-block-height,
      current-day: u1,
      is-active: true,
      owner: tx-sender,
      total-cases: u0,
      forgotten-cases: u0
    })
    (var-set current-sprint-id new-sprint-id)
    (ok new-sprint-id)
  )
)

(define-public (register-edge-case 
  (sprint-id uint) 
  (description (string-ascii 200)) 
  (priority uint))
  (let
    (
      (case-id (+ (var-get total-edge-cases) u1))
      (sprint-data (unwrap! (map-get? sprints sprint-id) err-not-found))
    )
    (asserts! (get is-active sprint-data) err-sprint-not-active)
    (asserts! (and (>= priority u1) (<= priority u5)) err-invalid-priority)
    
    (map-set edge-cases case-id {
      case-id: case-id,
      sprint-id: sprint-id,
      description: description,
      priority: priority,
      discovered-day: (get current-day sprint-data),
      is-forgotten: false,
      forgotten-at-day: u0,
      remembered-at-day: u0,
      reporter: tx-sender
    })
    
    (map-set user-cases { user: tx-sender, case-id: case-id } true)
    
    (map-set sprints sprint-id
      (merge sprint-data { total-cases: (+ (get total-cases sprint-data) u1) })
    )
    
    (var-set total-edge-cases case-id)
    (ok case-id)
  )
)

(define-public (advance-sprint-day (sprint-id uint))
  (let
    (
      (sprint-data (unwrap! (map-get? sprints sprint-id) err-not-found))
      (new-day (+ (get current-day sprint-data) u1))
    )
    (asserts! (is-eq tx-sender (get owner sprint-data)) err-unauthorized)
    (asserts! (get is-active sprint-data) err-sprint-not-active)
    (asserts! (<= new-day sprint-duration) err-invalid-day)
    
    (map-set sprints sprint-id
      (merge sprint-data { current-day: new-day })
    )
    (ok new-day)
  )
)

(define-public (trigger-amnesia (sprint-id uint) (case-id uint))
  (let
    (
      (sprint-data (unwrap! (map-get? sprints sprint-id) err-not-found))
      (case-data (unwrap! (map-get? edge-cases case-id) err-not-found))
    )
    (asserts! (is-eq (get sprint-id case-data) sprint-id) err-not-found)
    (asserts! (is-amnesia-day (get current-day sprint-data)) err-invalid-day)
    (asserts! (not (get is-forgotten case-data)) err-already-exists)
    
    (map-set edge-cases case-id
      (merge case-data {
        is-forgotten: true,
        forgotten-at-day: (get current-day sprint-data)
      })
    )
    
    (map-set sprints sprint-id
      (merge sprint-data { 
        forgotten-cases: (+ (get forgotten-cases sprint-data) u1) 
      })
    )
    
    (var-set forgotten-cases-count (+ (var-get forgotten-cases-count) u1))
    (ok true)
  )
)

(define-public (recover-memory (sprint-id uint) (case-id uint))
  (let
    (
      (sprint-data (unwrap! (map-get? sprints sprint-id) err-not-found))
      (case-data (unwrap! (map-get? edge-cases case-id) err-not-found))
    )
    (asserts! (is-eq (get sprint-id case-data) sprint-id) err-not-found)
    (asserts! (get is-forgotten case-data) err-not-found)
    (asserts! (is-eq tx-sender (get reporter case-data)) err-unauthorized)
    
    (map-set edge-cases case-id
      (merge case-data {
        is-forgotten: false,
        remembered-at-day: (get current-day sprint-data)
      })
    )
    
    (map-set sprints sprint-id
      (merge sprint-data { 
        forgotten-cases: (- (get forgotten-cases sprint-data) u1) 
      })
    )
    
    (var-set remembered-cases-count (+ (var-get remembered-cases-count) u1))
    (ok true)
  )
)

(define-public (close-sprint (sprint-id uint))
  (let
    (
      (sprint-data (unwrap! (map-get? sprints sprint-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner sprint-data)) err-unauthorized)
    (asserts! (get is-active sprint-data) err-sprint-not-active)
    
    (map-set sprints sprint-id
      (merge sprint-data { is-active: false })
    )
    (ok true)
  )
)

