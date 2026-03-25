;; Buffer Time Evaporation Calculator
;; Predicts exactly when your 2-day buffer becomes negative hours

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-amount (err u203))
(define-constant err-insufficient-buffer (err u204))
(define-constant err-project-closed (err u205))
(define-constant err-unauthorized (err u206))

(define-constant hours-per-day u24)
(define-constant default-buffer-days u2)
(define-constant min-evaporation-rate u1)
(define-constant max-evaporation-rate u10)

;; Data Variables
(define-data-var total-projects uint u0)
(define-data-var total-buffer-hours uint u0)
(define-data-var total-evaporated-hours uint u0)
(define-data-var total-deficit-hours uint u0)

;; Data Maps
(define-map projects
  uint
  {
    project-id: uint,
    project-name: (string-ascii 50),
    owner: principal,
    initial-buffer-hours: uint,
    current-buffer-hours: uint,
    evaporation-rate: uint,
    start-block: uint,
    last-update-block: uint,
    is-active: bool,
    total-consumed: uint,
    deficit-hours: uint
  }
)

(define-map buffer-events
  { project-id: uint, event-id: uint }
  {
    event-type: (string-ascii 20),
    hours-affected: uint,
    block-height: uint,
    initiator: principal,
    description: (string-ascii 200)
  }
)

(define-map project-event-count
  uint
  uint
)

(define-map user-projects
  { user: principal, project-id: uint }
  bool
)

(define-map buffer-allocations
  { project-id: uint, allocation-id: uint }
  {
    allocated-hours: uint,
    allocated-at: uint,
    reason: (string-ascii 100)
  }
)

;; Private Functions
(define-private (calculate-evaporation (hours uint) (rate uint) (blocks-passed uint))
  (let
    (
      (evaporation-per-block (/ (* hours rate) u100))
      (total-evaporation (* evaporation-per-block blocks-passed))
    )
    (if (> total-evaporation hours)
      hours
      total-evaporation
    )
  )
)

(define-private (predict-depletion-block (current-buffer uint) (rate uint))
  (if (is-eq rate u0)
    u0
    (let
      (
        (evaporation-per-block (/ (* current-buffer rate) u100))
      )
      (if (is-eq evaporation-per-block u0)
        u999999999
        (/ current-buffer evaporation-per-block)
      )
    )
  )
)

(define-private (calculate-deficit (consumed uint) (available uint))
  (if (> consumed available)
    (- consumed available)
    u0
  )
)

(define-private (get-fib-value (n uint))
  (if (is-eq n u0) u0
  (if (is-eq n u1) u1
  (if (is-eq n u2) u1
  (if (is-eq n u3) u2
  (if (is-eq n u4) u3
  (if (is-eq n u5) u5
  (if (is-eq n u6) u8
  (if (is-eq n u7) u13
  (if (is-eq n u8) u21
  (if (is-eq n u9) u34
  (if (is-eq n u10) u55
  u89
  )))))))))))
)

(define-private (hours-to-fibonacci-points (hours uint))
  (let
    (
      (normalized (/ hours u8))
    )
    (get-fib-value normalized)
  )
)

;; Read-Only Functions
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects project-id))
)

(define-read-only (get-buffer-event (project-id uint) (event-id uint))
  (ok (map-get? buffer-events { project-id: project-id, event-id: event-id }))
)

(define-read-only (get-project-event-count (project-id uint))
  (ok (default-to u0 (map-get? project-event-count project-id)))
)

(define-read-only (get-total-projects)
  (ok (var-get total-projects))
)

(define-read-only (get-total-buffer-hours)
  (ok (var-get total-buffer-hours))
)

(define-read-only (get-total-evaporated-hours)
  (ok (var-get total-evaporated-hours))
)

(define-read-only (get-total-deficit-hours)
  (ok (var-get total-deficit-hours))
)

(define-read-only (calculate-current-buffer (project-id uint))
  (match (map-get? projects project-id)
    project-data
      (let
        (
          (blocks-passed (- stacks-block-height (get last-update-block project-data)))
          (evaporated (calculate-evaporation 
            (get current-buffer-hours project-data)
            (get evaporation-rate project-data)
            blocks-passed
          ))
          (remaining (if (>= (get current-buffer-hours project-data) evaporated)
            (- (get current-buffer-hours project-data) evaporated)
            u0
          ))
        )
        (ok remaining)
      )
    err-not-found
  )
)

(define-read-only (predict-buffer-depletion (project-id uint))
  (match (map-get? projects project-id)
    project-data
      (let
        (
          (current-buffer (unwrap-panic (calculate-current-buffer project-id)))
          (blocks-remaining (predict-depletion-block 
            current-buffer 
            (get evaporation-rate project-data)
          ))
          (depletion-block (+ stacks-block-height blocks-remaining))
        )
        (ok {
          blocks-until-depletion: blocks-remaining,
          depletion-block-height: depletion-block,
          current-buffer-hours: current-buffer,
          will-go-negative: (> (get total-consumed project-data) (get initial-buffer-hours project-data))
        })
      )
    err-not-found
  )
)

(define-read-only (get-project-health (project-id uint))
  (match (map-get? projects project-id)
    project-data
      (let
        (
          (current-buffer (unwrap-panic (calculate-current-buffer project-id)))
          (health-percentage (if (is-eq (get initial-buffer-hours project-data) u0)
            u0
            (/ (* current-buffer u100) (get initial-buffer-hours project-data))
          ))
        )
        (ok {
          health-percentage: health-percentage,
          is-critical: (< health-percentage u25),
          is-deficit: (> (get deficit-hours project-data) u0),
          current-buffer: current-buffer
        })
      )
    err-not-found
  )
)

(define-read-only (convert-to-story-points (hours uint))
  (ok (hours-to-fibonacci-points hours))
)

;; Public Functions
(define-public (create-project (project-name (string-ascii 50)) (buffer-days uint) (evaporation-rate uint))
  (let
    (
      (project-id (+ (var-get total-projects) u1))
      (buffer-hours (* buffer-days hours-per-day))
    )
    (asserts! (and (>= evaporation-rate min-evaporation-rate) 
                   (<= evaporation-rate max-evaporation-rate)) 
              err-invalid-amount)
    
    (map-set projects project-id {
      project-id: project-id,
      project-name: project-name,
      owner: tx-sender,
      initial-buffer-hours: buffer-hours,
      current-buffer-hours: buffer-hours,
      evaporation-rate: evaporation-rate,
      start-block: stacks-block-height,
      last-update-block: stacks-block-height,
      is-active: true,
      total-consumed: u0,
      deficit-hours: u0
    })
    
    (map-set user-projects { user: tx-sender, project-id: project-id } true)
    (map-set project-event-count project-id u0)
    
    (var-set total-projects project-id)
    (var-set total-buffer-hours (+ (var-get total-buffer-hours) buffer-hours))
    
    (ok project-id)
  )
)

(define-public (consume-buffer (project-id uint) (hours uint) (reason (string-ascii 200)))
  (let
    (
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (current-buffer (unwrap! (calculate-current-buffer project-id) err-not-found))
      (event-count (default-to u0 (map-get? project-event-count project-id)))
      (new-event-id (+ event-count u1))
    )
    (asserts! (get is-active project-data) err-project-closed)
    (asserts! (> hours u0) err-invalid-amount)
    
    (let
      (
        (new-buffer (if (>= current-buffer hours)
          (- current-buffer hours)
          u0
        ))
        (new-deficit (calculate-deficit 
          (+ (get total-consumed project-data) hours)
          (get initial-buffer-hours project-data)
        ))
      )
      
      (map-set buffer-events { project-id: project-id, event-id: new-event-id } {
        event-type: "consumption",
        hours-affected: hours,
        block-height: stacks-block-height,
        initiator: tx-sender,
        description: reason
      })
      
      (map-set projects project-id
        (merge project-data {
          current-buffer-hours: new-buffer,
          total-consumed: (+ (get total-consumed project-data) hours),
          deficit-hours: new-deficit,
          last-update-block: stacks-block-height
        })
      )
      
      (map-set project-event-count project-id new-event-id)
      
      (var-set total-evaporated-hours (+ (var-get total-evaporated-hours) hours))
      (if (> new-deficit u0)
        (var-set total-deficit-hours (+ (var-get total-deficit-hours) hours))
        true
      )
      
      (ok new-buffer)
    )
  )
)

(define-public (add-buffer (project-id uint) (hours uint) (reason (string-ascii 100)))
  (let
    (
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (current-buffer (unwrap! (calculate-current-buffer project-id) err-not-found))
      (event-count (default-to u0 (map-get? project-event-count project-id)))
      (new-event-id (+ event-count u1))
    )
    (asserts! (get is-active project-data) err-project-closed)
    (asserts! (is-eq tx-sender (get owner project-data)) err-unauthorized)
    (asserts! (> hours u0) err-invalid-amount)
    
    (let
      (
        (new-buffer (+ current-buffer hours))
      )
      
      (map-set buffer-events { project-id: project-id, event-id: new-event-id } {
        event-type: "addition",
        hours-affected: hours,
        block-height: stacks-block-height,
        initiator: tx-sender,
        description: reason
      })
      
      (map-set projects project-id
        (merge project-data {
          current-buffer-hours: new-buffer,
          last-update-block: stacks-block-height
        })
      )
      
      (map-set project-event-count project-id new-event-id)
      (var-set total-buffer-hours (+ (var-get total-buffer-hours) hours))
      
      (ok new-buffer)
    )
  )
)

(define-public (update-evaporation-rate (project-id uint) (new-rate uint))
  (let
    (
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project-data)) err-unauthorized)
    (asserts! (get is-active project-data) err-project-closed)
    (asserts! (and (>= new-rate min-evaporation-rate) 
                   (<= new-rate max-evaporation-rate)) 
              err-invalid-amount)
    
    (map-set projects project-id
      (merge project-data {
        evaporation-rate: new-rate,
        last-update-block: stacks-block-height
      })
    )
    
    (ok new-rate)
  )
)

(define-public (close-project (project-id uint))
  (let
    (
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project-data)) err-unauthorized)
    (asserts! (get is-active project-data) err-project-closed)
    
    (map-set projects project-id
      (merge project-data { is-active: false })
    )
    
    (ok true)
  )
)

