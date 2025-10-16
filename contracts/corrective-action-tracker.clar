;; Corrective Action Tracker Smart Contract
;; Track corrective actions and quality improvements, manage non-conformance reports,
;; coordinate remediation efforts, measure improvement effectiveness, and prevent quality issues

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-ACTION-NOT-FOUND (err u201))
(define-constant ERR-INVALID-STATUS (err u202))
(define-constant ERR-REPORT-NOT-FOUND (err u203))
(define-constant ERR-INVALID-PRIORITY (err u204))
(define-constant ERR-INVALID-PARAMETERS (err u205))
(define-constant ERR-ACTION-COMPLETED (err u206))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u207))
(define-constant ERR-INVALID-EFFECTIVENESS (err u208))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Status constants
(define-constant STATUS-OPEN u1)
(define-constant STATUS-IN-PROGRESS u2)
(define-constant STATUS-UNDER-REVIEW u3)
(define-constant STATUS-COMPLETED u4)
(define-constant STATUS-CLOSED u5)
(define-constant STATUS-REJECTED u6)

;; Priority levels
(define-constant PRIORITY-LOW u1)
(define-constant PRIORITY-MEDIUM u2)
(define-constant PRIORITY-HIGH u3)
(define-constant PRIORITY-CRITICAL u4)
(define-constant PRIORITY-EMERGENCY u5)

;; Severity levels for non-conformance
(define-constant SEVERITY-MINOR u1)
(define-constant SEVERITY-MAJOR u2)
(define-constant SEVERITY-CRITICAL u3)
(define-constant SEVERITY-CATASTROPHIC u4)

;; Data variables
(define-data-var action-counter uint u0)
(define-data-var report-counter uint u0)
(define-data-var improvement-counter uint u0)
(define-data-var next-reviewer-id uint u1)

;; Non-conformance reports
(define-map non-conformance-reports
  { report-id: uint }
  {
    reporter: principal,
    facility: (string-ascii 200),
    department: (string-ascii 100),
    product-batch: (optional (string-ascii 100)),
    description: (string-ascii 1000),
    root-cause-analysis: (optional (string-ascii 800)),
    impact-assessment: (string-ascii 500),
    severity: uint,
    priority: uint,
    status: uint,
    reported-at: uint,
    updated-at: uint,
    evidence-links: (list 5 (string-ascii 200)),
    affected-processes: (list 10 (string-ascii 100)),
    potential-risks: (list 5 (string-ascii 200)),
    regulatory-implications: bool
  }
)

;; Corrective actions
(define-map corrective-actions
  { action-id: uint }
  {
    report-id: uint,
    title: (string-ascii 200),
    description: (string-ascii 800),
    assigned-to: principal,
    created-by: principal,
    priority: uint,
    status: uint,
    target-completion-date: uint,
    actual-completion-date: (optional uint),
    estimated-cost: uint,
    actual-cost: (optional uint),
    resources-required: (list 10 (string-ascii 100)),
    milestones: (list 5 (string-ascii 200)),
    verification-criteria: (string-ascii 500),
    created-at: uint,
    last-updated: uint,
    progress-percentage: uint
  }
)

;; Action progress tracking
(define-map action-progress
  { action-id: uint, milestone-id: uint }
  {
    milestone-description: (string-ascii 200),
    target-date: uint,
    completion-date: (optional uint),
    responsible-person: principal,
    status: uint,
    progress-notes: (string-ascii 400),
    verification-evidence: (optional (string-ascii 200)),
    completed: bool
  }
)

;; Quality improvement initiatives
(define-map improvement-initiatives
  { initiative-id: uint }
  {
    title: (string-ascii 200),
    description: (string-ascii 800),
    category: (string-ascii 100),
    initiated-by: principal,
    target-metrics: (list 5 (string-ascii 100)),
    baseline-measurements: (list 5 uint),
    target-improvements: (list 5 uint),
    current-measurements: (list 5 uint),
    improvement-percentage: uint,
    status: uint,
    budget-allocated: uint,
    budget-used: uint,
    start-date: uint,
    target-completion: uint,
    stakeholders: (list 10 principal),
    success-criteria: (string-ascii 400)
  }
)

;; Effectiveness measurements
(define-map effectiveness-tracking
  { action-id: uint }
  {
    pre-implementation-metrics: (list 5 uint),
    post-implementation-metrics: (list 5 uint),
    effectiveness-score: uint,
    improvement-achieved: uint,
    cost-benefit-ratio: uint,
    time-to-effectiveness: uint,
    sustainability-rating: uint,
    lessons-learned: (string-ascii 600),
    recommendations: (string-ascii 500),
    measured-by: principal,
    measurement-date: uint,
    follow-up-required: bool
  }
)

;; Review and approval system
(define-map action-reviews
  { action-id: uint, reviewer: principal }
  {
    review-type: (string-ascii 50),
    review-status: uint,
    comments: (string-ascii 500),
    approval-status: uint,
    reviewed-at: uint,
    recommended-changes: (optional (string-ascii 400))
  }
)

;; Authorized reviewers and approvers
(define-map authorized-reviewers
  { reviewer: principal }
  {
    name: (string-ascii 100),
    role: (string-ascii 100),
    authorization-level: uint,
    departments: (list 10 (string-ascii 100)),
    active: bool,
    approved-actions: uint,
    rejection-rate: uint
  }
)

;; Preventive measures tracking
(define-map preventive-measures
  { report-id: uint, measure-id: uint }
  {
    measure-description: (string-ascii 300),
    implementation-plan: (string-ascii 500),
    responsible-department: (string-ascii 100),
    target-implementation-date: uint,
    monitoring-frequency: uint,
    success-indicators: (list 5 (string-ascii 100)),
    implementation-status: uint,
    effectiveness-rating: uint
  }
)

;; Analytics and reporting data
(define-map quality-analytics
  { period: uint, category: (string-ascii 50) }
  {
    total-reports: uint,
    resolved-reports: uint,
    average-resolution-time: uint,
    cost-of-quality-issues: uint,
    cost-savings-achieved: uint,
    repeat-occurrence-rate: uint,
    customer-impact-incidents: uint,
    regulatory-violations: uint,
    improvement-trend: uint
  }
)

;; Public function: Report non-conformance
(define-public (report-non-conformance
  (facility (string-ascii 200))
  (department (string-ascii 100))
  (product-batch (optional (string-ascii 100)))
  (description (string-ascii 1000))
  (impact-assessment (string-ascii 500))
  (severity uint)
  (evidence-links (list 5 (string-ascii 200)))
  (affected-processes (list 10 (string-ascii 100)))
  (regulatory-implications bool)
)
  (let
    (
      (report-id (+ (var-get report-counter) u1))
    )
    (asserts! (and (>= severity SEVERITY-MINOR) (<= severity SEVERITY-CATASTROPHIC)) ERR-INVALID-PARAMETERS)
    (asserts! (> (len description) u0) ERR-INVALID-PARAMETERS)
    (map-set non-conformance-reports
      { report-id: report-id }
      {
        reporter: tx-sender,
        facility: facility,
        department: department,
        product-batch: product-batch,
        description: description,
        root-cause-analysis: none,
        impact-assessment: impact-assessment,
        severity: severity,
        priority: (if (>= severity SEVERITY-CRITICAL) PRIORITY-HIGH PRIORITY-MEDIUM),
        status: STATUS-OPEN,
        reported-at: stacks-block-height,
        updated-at: stacks-block-height,
        evidence-links: evidence-links,
        affected-processes: affected-processes,
        potential-risks: (list),
        regulatory-implications: regulatory-implications
      }
    )
    (var-set report-counter report-id)
    (let ((analytics-result (update-analytics-data report-id)))
      (ok report-id)
    )
  )
)

;; Public function: Create corrective action
(define-public (create-corrective-action
  (report-id uint)
  (title (string-ascii 200))
  (description (string-ascii 800))
  (assigned-to principal)
  (priority uint)
  (target-completion-date uint)
  (estimated-cost uint)
  (resources-required (list 10 (string-ascii 100)))
  (verification-criteria (string-ascii 500))
)
  (let
    (
      (action-id (+ (var-get action-counter) u1))
      (report (unwrap! (map-get? non-conformance-reports { report-id: report-id }) ERR-REPORT-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-eq tx-sender (get reporter report))) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= priority PRIORITY-LOW) (<= priority PRIORITY-EMERGENCY)) ERR-INVALID-PRIORITY)
    (asserts! (> target-completion-date stacks-block-height) ERR-INVALID-PARAMETERS)
    (map-set corrective-actions
      { action-id: action-id }
      {
        report-id: report-id,
        title: title,
        description: description,
        assigned-to: assigned-to,
        created-by: tx-sender,
        priority: priority,
        status: STATUS-OPEN,
        target-completion-date: target-completion-date,
        actual-completion-date: none,
        estimated-cost: estimated-cost,
        actual-cost: none,
        resources-required: resources-required,
        milestones: (list),
        verification-criteria: verification-criteria,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        progress-percentage: u0
      }
    )
    (var-set action-counter action-id)
    (ok action-id)
  )
)

;; Public function: Update action progress
(define-public (update-action-progress
  (action-id uint)
  (progress-percentage uint)
  (status uint)
  (notes (string-ascii 400))
)
  (let
    (
      (action (unwrap! (map-get? corrective-actions { action-id: action-id }) ERR-ACTION-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender (get assigned-to action)) (is-eq tx-sender (get created-by action))) ERR-NOT-AUTHORIZED)
    (asserts! (<= progress-percentage u100) ERR-INVALID-PARAMETERS)
    (asserts! (and (>= status STATUS-OPEN) (<= status STATUS-REJECTED)) ERR-INVALID-STATUS)
    (map-set corrective-actions
      { action-id: action-id }
      (merge action {
        progress-percentage: progress-percentage,
        status: status,
        last-updated: stacks-block-height,
        actual-completion-date: (if (is-eq status STATUS-COMPLETED) (some stacks-block-height) none)
      })
    )
    (ok true)
  )
)

;; Public function: Record action effectiveness
(define-public (record-effectiveness-measurement
  (action-id uint)
  (pre-metrics (list 5 uint))
  (post-metrics (list 5 uint))
  (effectiveness-score uint)
  (cost-benefit-ratio uint)
  (sustainability-rating uint)
  (lessons-learned (string-ascii 600))
  (follow-up-required bool)
)
  (let
    (
      (action (unwrap! (map-get? corrective-actions { action-id: action-id }) ERR-ACTION-NOT-FOUND))
      (improvement-achieved (calculate-improvement-percentage pre-metrics post-metrics))
    )
    (asserts! (is-eq (get status action) STATUS-COMPLETED) ERR-INVALID-STATUS)
    (asserts! (<= effectiveness-score u100) ERR-INVALID-EFFECTIVENESS)
    (map-set effectiveness-tracking
      { action-id: action-id }
      {
        pre-implementation-metrics: pre-metrics,
        post-implementation-metrics: post-metrics,
        effectiveness-score: effectiveness-score,
        improvement-achieved: improvement-achieved,
        cost-benefit-ratio: cost-benefit-ratio,
        time-to-effectiveness: (- stacks-block-height (get created-at action)),
        sustainability-rating: sustainability-rating,
        lessons-learned: lessons-learned,
        recommendations: "",
        measured-by: tx-sender,
        measurement-date: stacks-block-height,
        follow-up-required: follow-up-required
      }
    )
    (ok improvement-achieved)
  )
)

;; Public function: Create improvement initiative
(define-public (create-improvement-initiative
  (title (string-ascii 200))
  (description (string-ascii 800))
  (category (string-ascii 100))
  (target-metrics (list 5 (string-ascii 100)))
  (baseline-measurements (list 5 uint))
  (target-improvements (list 5 uint))
  (budget-allocated uint)
  (target-completion uint)
  (stakeholders (list 10 principal))
  (success-criteria (string-ascii 400))
)
  (let
    (
      (initiative-id (+ (var-get improvement-counter) u1))
    )
    (asserts! (> (len title) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> target-completion stacks-block-height) ERR-INVALID-PARAMETERS)
    (map-set improvement-initiatives
      { initiative-id: initiative-id }
      {
        title: title,
        description: description,
        category: category,
        initiated-by: tx-sender,
        target-metrics: target-metrics,
        baseline-measurements: baseline-measurements,
        target-improvements: target-improvements,
        current-measurements: baseline-measurements,
        improvement-percentage: u0,
        status: STATUS-OPEN,
        budget-allocated: budget-allocated,
        budget-used: u0,
        start-date: stacks-block-height,
        target-completion: target-completion,
        stakeholders: stakeholders,
        success-criteria: success-criteria
      }
    )
    (var-set improvement-counter initiative-id)
    (ok initiative-id)
  )
)

;; Private function: Calculate improvement percentage
(define-private (calculate-improvement-percentage (pre-metrics (list 5 uint)) (post-metrics (list 5 uint)))
  (let
    (
      (pre-avg (/ (fold + pre-metrics u0) (len pre-metrics)))
      (post-avg (/ (fold + post-metrics u0) (len post-metrics)))
    )
    (if (> pre-avg u0)
      (/ (* (- post-avg pre-avg) u100) pre-avg)
      u0
    )
  )
)

;; Private function: Update analytics data
(define-private (update-analytics-data (report-id uint))
  (let
    (
      (current-period (/ stacks-block-height u1000))
      (current-analytics (default-to
        { total-reports: u0, resolved-reports: u0, average-resolution-time: u0,
          cost-of-quality-issues: u0, cost-savings-achieved: u0, repeat-occurrence-rate: u0,
          customer-impact-incidents: u0, regulatory-violations: u0, improvement-trend: u0 }
        (map-get? quality-analytics { period: current-period, category: "monthly" })
      ))
      (new-total (+ (get total-reports current-analytics) u1))
    )
    (map-set quality-analytics
      { period: current-period, category: "monthly" }
      (merge current-analytics { total-reports: new-total })
    )
    (ok true)
  )
)

;; Read-only function: Get non-conformance report
(define-read-only (get-non-conformance-report (report-id uint))
  (map-get? non-conformance-reports { report-id: report-id })
)

;; Read-only function: Get corrective action
(define-read-only (get-corrective-action (action-id uint))
  (map-get? corrective-actions { action-id: action-id })
)

;; Read-only function: Get effectiveness measurement
(define-read-only (get-effectiveness-measurement (action-id uint))
  (map-get? effectiveness-tracking { action-id: action-id })
)

;; Read-only function: Get improvement initiative
(define-read-only (get-improvement-initiative (initiative-id uint))
  (map-get? improvement-initiatives { initiative-id: initiative-id })
)

;; Read-only function: Get quality analytics
(define-read-only (get-quality-analytics (period uint) (category (string-ascii 50)))
  (map-get? quality-analytics { period: period, category: category })
)

;; Read-only function: Get current counters
(define-read-only (get-counters)
  {
    reports: (var-get report-counter),
    actions: (var-get action-counter),
    improvements: (var-get improvement-counter)
  }
)
