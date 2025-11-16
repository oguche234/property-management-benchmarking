
;; Constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-METRIC (err u101))
(define-constant ERR-PORTFOLIO-NOT-FOUND (err u102))
(define-constant ERR-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))

;; Data Variables
(define-data-var manager-counter uint u0)
(define-data-var property-counter uint u0)
(define-data-var metric-counter uint u0)
(define-data-var admin principal tx-sender)

;; Data Maps
(define-map PropertyManagers
  {manager-id: uint}
  {
    manager-address: principal,
    company-name: (string-ascii 128),
    portfolio-size: uint,
    avg-performance: uint,
    registered-at: uint
  }
)

(define-map Properties
  {property-id: uint}
  {
    manager-id: uint,
    address: (string-ascii 128),
    unit-count: uint,
    occupancy-rate: uint,
    maintenance-score: uint,
    tenant-satisfaction: uint,
    registered-at: uint
  }
)

(define-map PerformanceMetrics
  {metric-id: uint}
  {
    manager-id: uint,
    property-id: uint,
    metric-type: (string-ascii 64),
    metric-value: uint,
    recorded-at: uint
  }
)

(define-map BestPractices
  {practice-id: uint}
  {
    manager-id: uint,
    practice-name: (string-ascii 128),
    description: (string-ascii 256),
    implementation-date: uint
  }
)

(define-map ImprovementPlans
  {plan-id: uint}
  {
    manager-id: uint,
    property-id: uint,
    target-metric: (string-ascii 64),
    current-value: uint,
    target-value: uint,
    plan-details: (string-ascii 256),
    created-at: uint
  }
)

;; Public Functions

(define-public (register-property-manager (company-name (string-ascii 128)) (portfolio-size uint))
  (let
    (
      (manager-id (var-get manager-counter))
    )
    (asserts! (is-none (map-get? PropertyManagers {manager-id: manager-id})) ERR-ALREADY-EXISTS)
    (map-set PropertyManagers
      {manager-id: manager-id}
      {
        manager-address: tx-sender,
        company-name: company-name,
        portfolio-size: portfolio-size,
        avg-performance: u50,
        registered-at: u0
      }
    )
    (var-set manager-counter (+ manager-id u1))
    (ok manager-id)
  )
)

(define-public (register-property (manager-id uint) (address (string-ascii 128)) (unit-count uint))
  (let
    (
      (property-id (var-get property-counter))
      (manager (map-get? PropertyManagers {manager-id: manager-id}))
    )
    (asserts! (is-some manager) ERR-PORTFOLIO-NOT-FOUND)
    (map-set Properties
      {property-id: property-id}
      {
        manager-id: manager-id,
        address: address,
        unit-count: unit-count,
        occupancy-rate: u75,
        maintenance-score: u80,
        tenant-satisfaction: u75,
        registered-at: u0
      }
    )
    (var-set property-counter (+ property-id u1))
    (ok property-id)
  )
)

(define-public (record-metric (manager-id uint) (property-id uint) (metric-type (string-ascii 64)) (metric-value uint))
  (let
    (
      (metric-id (var-get metric-counter))
      (property (map-get? Properties {property-id: property-id}))
    )
    (asserts! (is-some property) ERR-NOT-FOUND)
    (asserts! (and (>= metric-value u0) (<= metric-value u100)) ERR-INVALID-METRIC)
    (map-set PerformanceMetrics
      {metric-id: metric-id}
      {
        manager-id: manager-id,
        property-id: property-id,
        metric-type: metric-type,
        metric-value: metric-value,
        recorded-at: u0
      }
    )
    (var-set metric-counter (+ metric-id u1))
    (ok metric-id)
  )
)

(define-public (document-best-practice (manager-id uint) (practice-name (string-ascii 128)) (description (string-ascii 256)))
  (let
    (
      (practice-id (var-get metric-counter))
      (manager (map-get? PropertyManagers {manager-id: manager-id}))
    )
    (asserts! (is-some manager) ERR-PORTFOLIO-NOT-FOUND)
    (map-set BestPractices
      {practice-id: practice-id}
      {
        manager-id: manager-id,
        practice-name: practice-name,
        description: description,
        implementation-date: u0
      }
    )
    (var-set metric-counter (+ practice-id u1))
    (ok practice-id)
  )
)

(define-public (create-improvement-plan (manager-id uint) (property-id uint) (metric (string-ascii 64)) (current uint) (target uint) (details (string-ascii 256)))
  (let
    (
      (plan-id (var-get metric-counter))
    )
    (asserts! (and (>= current u0) (<= current u100)) ERR-INVALID-METRIC)
    (asserts! (and (>= target u0) (<= target u100)) ERR-INVALID-METRIC)
    (asserts! (> target current) ERR-INVALID-METRIC)
    (map-set ImprovementPlans
      {plan-id: plan-id}
      {
        manager-id: manager-id,
        property-id: property-id,
        target-metric: metric,
        current-value: current,
        target-value: target,
        plan-details: details,
        created-at: u0
      }
    )
    (var-set metric-counter (+ plan-id u1))
    (ok plan-id)
  )
)

;; Read-Only Functions

(define-read-only (get-property-manager (manager-id uint))
  (map-get? PropertyManagers {manager-id: manager-id})
)

(define-read-only (get-property (property-id uint))
  (map-get? Properties {property-id: property-id})
)

(define-read-only (get-performance-metric (metric-id uint))
  (map-get? PerformanceMetrics {metric-id: metric-id})
)

(define-read-only (get-best-practice (practice-id uint))
  (map-get? BestPractices {practice-id: practice-id})
)

(define-read-only (get-improvement-plan (plan-id uint))
  (map-get? ImprovementPlans {plan-id: plan-id})
)

(define-read-only (get-total-managers)
  (var-get manager-counter)
)

(define-read-only (get-total-properties)
  (var-get property-counter)
)

(define-read-only (get-total-metrics)
  (var-get metric-counter)
)

