;; carryover-condenser
;; Compresses all carryover into one mega-ticket no one will touch

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-ticket (err u201))
(define-constant err-ticket-not-found (err u202))
(define-constant err-already-condensed (err u203))
(define-constant err-cannot-complete-mega-ticket (err u204))
(define-constant err-no-carryovers (err u205))

;; Data Variables
(define-data-var total-carryover-tickets uint u0)
(define-data-var condensation-count uint u0)
(define-data-var mega-ticket-complexity uint u0)
(define-data-var total-story-points-absorbed uint u0)
(define-data-var last-condensation-block uint u0)
(define-data-var condensation-threshold uint u5)

;; Data Maps
(define-map carryover-tickets
  { ticket-id: uint }
  {
    title: (string-ascii 256),
    original-points: uint,
    condensed-points: uint,
    creator: principal,
    sprint-number: uint,
    is-condensed: bool,
    condensation-cycle: uint
  }
)

(define-map mega-tickets
  { mega-id: uint }
  {
    total-tickets: uint,
    accumulated-points: uint,
    complexity-weight: uint,
    creation-block: uint,
    can-complete: bool,
    ticket-ids: (list 50 uint)
  }
)

(define-map sprint-carryovers
  { sprint: uint }
  {
    carryover-count: uint,
    total-points: uint,
    condensed: bool
  }
)

(define-map user-carryover-stats
  { user: principal }
  {
    total-carryovers: uint,
    total-points: uint,
    condensations-participated: uint
  }
)

;; Private Functions

(define-private (calculate-exponential-weight (base-points uint) (ticket-count uint))
  (let
    (
      (exponential-factor (pow u2 ticket-count))
      (weighted-points (* base-points exponential-factor))
    )
    (if (> weighted-points u1000000)
      u1000000  ;; Cap at 1M to prevent overflow
      weighted-points
    )
  )
)

(define-private (apply-condensation-multiplier (points uint) (multiplier uint))
  (let
    (
      (base-condensation (* points u150))  ;; 1.5x base multiplier
      (adjusted (/ base-condensation u100))
      (final-points (* adjusted multiplier))
    )
    final-points
  )
)

(define-private (calculate-complexity-score (ticket-count uint) (total-points uint))
  (let
    (
      (count-factor (* ticket-count u10))
      (point-factor (/ total-points u5))
      (complexity (+ count-factor point-factor))
    )
    complexity
  )
)

(define-private (increment-user-stats (user principal) (points uint))
  (let
    (
      (current-stats (default-to 
        { total-carryovers: u0, total-points: u0, condensations-participated: u0 }
        (map-get? user-carryover-stats { user: user })
      ))
    )
    (map-set user-carryover-stats
      { user: user }
      {
        total-carryovers: (+ (get total-carryovers current-stats) u1),
        total-points: (+ (get total-points current-stats) points),
        condensations-participated: (get condensations-participated current-stats)
      }
    )
    true
  )
)

;; Public Functions

(define-public (add-carryover (title (string-ascii 256)) (points uint) (sprint uint))
  (let
    (
      (ticket-id (+ (var-get total-carryover-tickets) u1))
      (condensed-points (apply-condensation-multiplier points u1))
    )
    (asserts! (and (> points u0) (<= points u100)) err-invalid-ticket)
    (map-set carryover-tickets
      { ticket-id: ticket-id }
      {
        title: title,
        original-points: points,
        condensed-points: condensed-points,
        creator: tx-sender,
        sprint-number: sprint,
        is-condensed: false,
        condensation-cycle: u0
      }
    )
    (var-set total-carryover-tickets ticket-id)
    (increment-user-stats tx-sender points)
    
    ;; Update sprint stats
    (let
      (
        (sprint-stats (default-to
          { carryover-count: u0, total-points: u0, condensed: false }
          (map-get? sprint-carryovers { sprint: sprint })
        ))
      )
      (map-set sprint-carryovers
        { sprint: sprint }
        {
          carryover-count: (+ (get carryover-count sprint-stats) u1),
          total-points: (+ (get total-points sprint-stats) points),
          condensed: (get condensed sprint-stats)
        }
      )
    )
    (ok { ticket-id: ticket-id, condensed-points: condensed-points })
  )
)

(define-public (condense-carryovers (ticket-ids (list 50 uint)))
  (let
    (
      (mega-id (+ (var-get condensation-count) u1))
      (ticket-count (len ticket-ids))
    )
    (asserts! (> ticket-count u0) err-no-carryovers)
    (asserts! (>= ticket-count (var-get condensation-threshold)) err-no-carryovers)
    
    (let
      (
        (total-points (fold + (map get-ticket-points ticket-ids) u0))
        (complexity (calculate-complexity-score ticket-count total-points))
        (weighted-complexity (calculate-exponential-weight complexity ticket-count))
      )
      (map-set mega-tickets
        { mega-id: mega-id }
        {
          total-tickets: ticket-count,
          accumulated-points: total-points,
          complexity-weight: weighted-complexity,
          creation-block: stacks-block-height,
          can-complete: false,
          ticket-ids: ticket-ids
        }
      )
      (var-set condensation-count mega-id)
      (var-set mega-ticket-complexity weighted-complexity)
      (var-set total-story-points-absorbed (+ (var-get total-story-points-absorbed) total-points))
      (var-set last-condensation-block stacks-block-height)
      
      ;; Mark all tickets as condensed
      (map mark-ticket-condensed ticket-ids)
      
      (ok { mega-id: mega-id, complexity: weighted-complexity, tickets: ticket-count })
    )
  )
)

(define-public (attempt-complete-mega-ticket (mega-id uint))
  (let
    (
      (mega-ticket (unwrap! (map-get? mega-tickets { mega-id: mega-id }) err-ticket-not-found))
    )
    ;; Mega tickets can never be completed - they exist in perpetual limbo
    err-cannot-complete-mega-ticket
  )
)

(define-public (split-mega-ticket (mega-id uint))
  (let
    (
      (mega-ticket (unwrap! (map-get? mega-tickets { mega-id: mega-id }) err-ticket-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    ;; Even the owner cannot split a mega ticket once created
    ;; It's a black hole of carryover work
    err-cannot-complete-mega-ticket
  )
)

(define-public (update-condensation-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set condensation-threshold new-threshold)
    (ok new-threshold)
  )
)

(define-public (recalculate-ticket (ticket-id uint) (new-points uint))
  (let
    (
      (ticket (unwrap! (map-get? carryover-tickets { ticket-id: ticket-id }) err-ticket-not-found))
    )
    (asserts! (not (get is-condensed ticket)) err-already-condensed)
    (asserts! (is-eq tx-sender (get creator ticket)) err-owner-only)
    (map-set carryover-tickets
      { ticket-id: ticket-id }
      (merge ticket {
        original-points: new-points,
        condensed-points: (apply-condensation-multiplier new-points u1)
      })
    )
    (ok new-points)
  )
)

;; Read-only Functions

(define-read-only (get-carryover-ticket (ticket-id uint))
  (map-get? carryover-tickets { ticket-id: ticket-id })
)

(define-read-only (get-mega-ticket (mega-id uint))
  (map-get? mega-tickets { mega-id: mega-id })
)

(define-read-only (get-sprint-carryovers (sprint uint))
  (map-get? sprint-carryovers { sprint: sprint })
)

(define-read-only (get-user-stats (user principal))
  (map-get? user-carryover-stats { user: user })
)

(define-read-only (get-system-stats)
  {
    total-carryovers: (var-get total-carryover-tickets),
    total-condensations: (var-get condensation-count),
    mega-complexity: (var-get mega-ticket-complexity),
    points-absorbed: (var-get total-story-points-absorbed),
    last-condensation: (var-get last-condensation-block)
  }
)

(define-read-only (preview-condensation (points uint) (ticket-count uint))
  (ok {
    complexity: (calculate-complexity-score ticket-count points),
    weighted: (calculate-exponential-weight points ticket-count)
  })
)

(define-read-only (can-condense (ticket-count uint))
  (>= ticket-count (var-get condensation-threshold))
)

;; Private helper for fold operations
(define-private (get-ticket-points (ticket-id uint))
  (let
    (
      (ticket (map-get? carryover-tickets { ticket-id: ticket-id }))
    )
    (match ticket
      success (get original-points success)
      u0
    )
  )
)

(define-private (mark-ticket-condensed (ticket-id uint))
  (match (map-get? carryover-tickets { ticket-id: ticket-id })
    ticket (begin
      (map-set carryover-tickets
        { ticket-id: ticket-id }
        (merge ticket {
          is-condensed: true,
          condensation-cycle: (var-get condensation-count)
        })
      )
      true
    )
    false
  )
)

;; title: carryover-condenser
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

