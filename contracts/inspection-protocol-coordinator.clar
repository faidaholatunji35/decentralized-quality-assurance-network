;; Inspection Protocol Coordinator Contract
;; Coordinate quality inspections and testing protocols, manage inspection schedules,
;; track test results, verify compliance standards, and ensure product quality

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u500))
(define-constant ERR-PROTOCOL-NOT-FOUND (err u501))
(define-constant ERR-INSPECTION-NOT-FOUND (err u502))
(define-constant ERR-INVALID-PARAMETERS (err u503))
(define-constant ERR-PROTOCOL-ALREADY-EXISTS (err u504))
(define-constant ERR-INSPECTION-COMPLETED (err u505))
(define-constant ERR-INVALID-STATUS (err u506))
(define-constant ERR-COMPLIANCE-FAILED (err u507))
(define-constant ERR-TEST-RESULT-INVALID (err u508))

;; Inspection status constants
(define-constant INSPECTION-STATUS-SCHEDULED u1)
(define-constant INSPECTION-STATUS-IN-PROGRESS u2)
(define-constant INSPECTION-STATUS-COMPLETED u3)
(define-constant INSPECTION-STATUS-FAILED u4)
(define-constant INSPECTION-STATUS-CANCELLED u5)

;; Protocol status constants
(define-constant PROTOCOL-STATUS-ACTIVE u1)
(define-constant PROTOCOL-STATUS-INACTIVE u2)
(define-constant PROTOCOL-STATUS-DEPRECATED u3)

;; Quality levels
(define-constant QUALITY-LEVEL-EXCELLENT u5)
(define-constant QUALITY-LEVEL-GOOD u4)
(define-constant QUALITY-LEVEL-ACCEPTABLE u3)
(define-constant QUALITY-LEVEL-POOR u2)
(define-constant QUALITY-LEVEL-FAILED u1)

;; Data Maps

;; Quality inspection protocols
(define-map inspection-protocols
  { protocol-id: uint }
  {
    creator: principal,
    name: (string-ascii 200),
    description: (string-ascii 500),
    category: (string-ascii 100),
    test-parameters: (list 20 (string-ascii 100)),
    acceptance-criteria: (string-ascii 400),
    compliance-standards: (list 10 (string-ascii 100)),
    minimum-quality-score: uint,
    inspection-duration: uint,
    required-certifications: (list 5 (string-ascii 100)),
    status: uint,
    version: uint,
    created-at: uint,
    last-updated: uint
  }
)

;; Scheduled inspections
(define-map inspections
  { inspection-id: uint }
  {
    protocol-id: uint,
    inspector: principal,
    facility: (string-ascii 200),
    product-batch: (string-ascii 100),
    scheduled-date: uint,
    actual-start-date: uint,
    completion-date: uint,
    status: uint,
    priority: uint,
    notes: (string-ascii 300),
    created-by: principal,
    created-at: uint
  }
)

;; Test results and measurements
(define-map test-results
  { inspection-id: uint, test-id: uint }
  {
    test-parameter: (string-ascii 100),
    measured-value: uint,
    expected-range-min: uint,
    expected-range-max: uint,
    unit-of-measure: (string-ascii 20),
    test-method: (string-ascii 100),
    equipment-used: (string-ascii 100),
    operator: principal,
    timestamp: uint,
    passed: bool,
    deviation-percentage: uint
  }
)

;; Compliance verification records
(define-map compliance-verifications
  { inspection-id: uint }
  {
    overall-compliance-score: uint,
    standards-verified: (list 10 (string-ascii 100)),
    standards-failed: (list 10 (string-ascii 100)),
    compliance-percentage: uint,
    regulatory-requirements-met: bool,
    certification-status: uint,
    auditor: principal,
    verification-date: uint,
    recommendations: (string-ascii 400),
    next-review-date: uint
  }
)

;; Quality metrics and statistics
(define-map quality-metrics
  { facility: (string-ascii 200), period: uint }
  {
    total-inspections: uint,
    passed-inspections: uint,
    failed-inspections: uint,
    average-quality-score: uint,
    compliance-rate: uint,
    defect-rate: uint,
    improvement-trend: uint,
    cost-of-quality: uint,
    last-calculated: uint
  }
)

;; Inspector credentials and certifications
(define-map inspector-credentials
  { inspector: principal }
  {
    name: (string-ascii 100),
    certifications: (list 10 (string-ascii 100)),
    specializations: (list 10 (string-ascii 100)),
    experience-years: uint,
    total-inspections: uint,
    success-rate: uint,
    is-certified: bool,
    certification-expiry: uint,
    registered-date: uint,
    is-active: bool
  }
)

;; Equipment calibration records
(define-map equipment-calibration
  { equipment-id: (string-ascii 100) }
  {
    equipment-type: (string-ascii 100),
    manufacturer: (string-ascii 100),
    model: (string-ascii 100),
    serial-number: (string-ascii 50),
    last-calibration-date: uint,
    next-calibration-due: uint,
    calibration-status: uint,
    accuracy-specification: uint,
    calibrated-by: principal,
    certification-number: (string-ascii 50),
    is-operational: bool
  }
)

;; Data Variables
(define-data-var protocol-counter uint u0)
(define-data-var inspection-counter uint u0)
(define-data-var test-counter uint u0)
(define-data-var minimum-compliance-score uint u80) ;; 80% minimum compliance
(define-data-var quality-threshold uint u70) ;; 70% quality threshold

;; Private Functions

;; Validate protocol parameters
(define-private (validate-protocol-params (name (string-ascii 200)) (minimum-quality uint) (duration uint))
  (and
    (> (len name) u0)
    (>= minimum-quality u50)
    (<= minimum-quality u100)
    (> duration u0)
    (<= duration u480) ;; Max 8 hours
  )
)

;; Calculate quality score based on test results
(define-private (calculate-quality-score (passed-tests uint) (total-tests uint))
  (if (> total-tests u0)
    (/ (* passed-tests u100) total-tests)
    u0
  )
)

;; Check if inspector is authorized and certified
(define-private (is-inspector-authorized (inspector principal))
  (match (map-get? inspector-credentials {inspector: inspector})
    credentials (and
      (get is-certified credentials)
      (get is-active credentials)
      (> (get certification-expiry credentials) stacks-block-height)
    )
    false
  )
)

;; Validate test result within acceptable range
(define-private (validate-test-result (measured uint) (min-range uint) (max-range uint))
  (and
    (>= measured min-range)
    (<= measured max-range)
  )
)

;; Calculate compliance percentage
(define-private (calculate-compliance-percentage (standards-met uint) (total-standards uint))
  (if (> total-standards u0)
    (/ (* standards-met u100) total-standards)
    u0
  )
)

;; Check protocol authorization
(define-private (is-protocol-authorized (protocol-id uint) (user principal))
  (match (map-get? inspection-protocols {protocol-id: protocol-id})
    protocol (or
      (is-eq user (get creator protocol))
      (is-eq user CONTRACT-OWNER)
    )
    false
  )
)

;; Public Functions

;; Register inspector with credentials
(define-public (register-inspector
  (name (string-ascii 100))
  (certifications (list 10 (string-ascii 100)))
  (specializations (list 10 (string-ascii 100)))
  (experience-years uint)
)
  (begin
    (asserts! (> (len name) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> (len certifications) u0) ERR-INVALID-PARAMETERS)
    
    ;; Register inspector credentials
    (map-set inspector-credentials
      {inspector: tx-sender}
      {
        name: name,
        certifications: certifications,
        specializations: specializations,
        experience-years: experience-years,
        total-inspections: u0,
        success-rate: u100,
        is-certified: true,
        certification-expiry: (+ stacks-block-height u52560), ;; ~1 year
        registered-date: stacks-block-height,
        is-active: true
      }
    )
    
    (print {event: "inspector-registered", inspector: tx-sender, name: name})
    (ok tx-sender)
  )
)

;; Create a new inspection protocol
(define-public (create-inspection-protocol
  (name (string-ascii 200))
  (description (string-ascii 500))
  (category (string-ascii 100))
  (test-parameters (list 20 (string-ascii 100)))
  (acceptance-criteria (string-ascii 400))
  (compliance-standards (list 10 (string-ascii 100)))
  (minimum-quality-score uint)
  (inspection-duration uint)
  (required-certifications (list 5 (string-ascii 100)))
)
  (let (
    (protocol-id (+ (var-get protocol-counter) u1))
  )
    (asserts! (validate-protocol-params name minimum-quality-score inspection-duration) ERR-INVALID-PARAMETERS)
    (asserts! (> (len test-parameters) u0) ERR-INVALID-PARAMETERS)
    
    ;; Create inspection protocol
    (map-set inspection-protocols
      {protocol-id: protocol-id}
      {
        creator: tx-sender,
        name: name,
        description: description,
        category: category,
        test-parameters: test-parameters,
        acceptance-criteria: acceptance-criteria,
        compliance-standards: compliance-standards,
        minimum-quality-score: minimum-quality-score,
        inspection-duration: inspection-duration,
        required-certifications: required-certifications,
        status: PROTOCOL-STATUS-ACTIVE,
        version: u1,
        created-at: stacks-block-height,
        last-updated: stacks-block-height
      }
    )
    
    ;; Update counter
    (var-set protocol-counter protocol-id)
    
    (print {event: "protocol-created", protocol-id: protocol-id, name: name})
    (ok protocol-id)
  )
)

;; Schedule a new inspection
(define-public (schedule-inspection
  (protocol-id uint)
  (inspector principal)
  (facility (string-ascii 200))
  (product-batch (string-ascii 100))
  (scheduled-date uint)
  (priority uint)
  (notes (string-ascii 300))
)
  (let (
    (inspection-id (+ (var-get inspection-counter) u1))
    (protocol (unwrap! (map-get? inspection-protocols {protocol-id: protocol-id}) ERR-PROTOCOL-NOT-FOUND))
  )
    (asserts! (is-eq (get status protocol) PROTOCOL-STATUS-ACTIVE) ERR-INVALID-STATUS)
    (asserts! (is-inspector-authorized inspector) ERR-UNAUTHORIZED)
    (asserts! (> scheduled-date stacks-block-height) ERR-INVALID-PARAMETERS)
    (asserts! (<= priority u5) ERR-INVALID-PARAMETERS)
    
    ;; Create inspection record
    (map-set inspections
      {inspection-id: inspection-id}
      {
        protocol-id: protocol-id,
        inspector: inspector,
        facility: facility,
        product-batch: product-batch,
        scheduled-date: scheduled-date,
        actual-start-date: u0,
        completion-date: u0,
        status: INSPECTION-STATUS-SCHEDULED,
        priority: priority,
        notes: notes,
        created-by: tx-sender,
        created-at: stacks-block-height
      }
    )
    
    ;; Update counter
    (var-set inspection-counter inspection-id)
    
    (print {event: "inspection-scheduled", inspection-id: inspection-id, protocol-id: protocol-id, inspector: inspector})
    (ok inspection-id)
  )
)

;; Start an inspection
(define-public (start-inspection (inspection-id uint))
  (let (
    (inspection (unwrap! (map-get? inspections {inspection-id: inspection-id}) ERR-INSPECTION-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get inspector inspection)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status inspection) INSPECTION-STATUS-SCHEDULED) ERR-INVALID-STATUS)
    
    ;; Update inspection status
    (map-set inspections
      {inspection-id: inspection-id}
      (merge inspection {
        status: INSPECTION-STATUS-IN-PROGRESS,
        actual-start-date: stacks-block-height
      })
    )
    
    (print {event: "inspection-started", inspection-id: inspection-id})
    (ok true)
  )
)

;; Record test results
(define-public (record-test-result
  (inspection-id uint)
  (test-parameter (string-ascii 100))
  (measured-value uint)
  (expected-range-min uint)
  (expected-range-max uint)
  (unit-of-measure (string-ascii 20))
  (test-method (string-ascii 100))
  (equipment-used (string-ascii 100))
)
  (let (
    (inspection (unwrap! (map-get? inspections {inspection-id: inspection-id}) ERR-INSPECTION-NOT-FOUND))
    (test-id (+ (var-get test-counter) u1))
    (test-passed (validate-test-result measured-value expected-range-min expected-range-max))
    (deviation (if test-passed u0 (if (> measured-value expected-range-max)
                                    (/ (* (- measured-value expected-range-max) u100) expected-range-max)
                                    (/ (* (- expected-range-min measured-value) u100) expected-range-min))))
  )
    (asserts! (is-eq tx-sender (get inspector inspection)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status inspection) INSPECTION-STATUS-IN-PROGRESS) ERR-INVALID-STATUS)
    
    ;; Record test result
    (map-set test-results
      {inspection-id: inspection-id, test-id: test-id}
      {
        test-parameter: test-parameter,
        measured-value: measured-value,
        expected-range-min: expected-range-min,
        expected-range-max: expected-range-max,
        unit-of-measure: unit-of-measure,
        test-method: test-method,
        equipment-used: equipment-used,
        operator: tx-sender,
        timestamp: stacks-block-height,
        passed: test-passed,
        deviation-percentage: deviation
      }
    )
    
    ;; Update test counter
    (var-set test-counter test-id)
    
    (print {event: "test-result-recorded", inspection-id: inspection-id, test-id: test-id, passed: test-passed})
    (ok test-id)
  )
)

;; Complete inspection with compliance verification
(define-public (complete-inspection
  (inspection-id uint)
  (overall-compliance-score uint)
  (standards-verified (list 10 (string-ascii 100)))
  (standards-failed (list 10 (string-ascii 100)))
  (recommendations (string-ascii 400))
)
  (let (
    (inspection (unwrap! (map-get? inspections {inspection-id: inspection-id}) ERR-INSPECTION-NOT-FOUND))
    (compliance-percentage (calculate-compliance-percentage (len standards-verified) (+ (len standards-verified) (len standards-failed))))
    (regulatory-met (>= compliance-percentage (var-get minimum-compliance-score)))
    (final-status (if regulatory-met INSPECTION-STATUS-COMPLETED INSPECTION-STATUS-FAILED))
  )
    (asserts! (is-eq tx-sender (get inspector inspection)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status inspection) INSPECTION-STATUS-IN-PROGRESS) ERR-INVALID-STATUS)
    (asserts! (<= overall-compliance-score u100) ERR-INVALID-PARAMETERS)
    
    ;; Update inspection completion
    (map-set inspections
      {inspection-id: inspection-id}
      (merge inspection {
        status: final-status,
        completion-date: stacks-block-height
      })
    )
    
    ;; Record compliance verification
    (map-set compliance-verifications
      {inspection-id: inspection-id}
      {
        overall-compliance-score: overall-compliance-score,
        standards-verified: standards-verified,
        standards-failed: standards-failed,
        compliance-percentage: compliance-percentage,
        regulatory-requirements-met: regulatory-met,
        certification-status: (if regulatory-met u1 u0),
        auditor: tx-sender,
        verification-date: stacks-block-height,
        recommendations: recommendations,
        next-review-date: (+ stacks-block-height u8760) ;; ~6 months
      }
    )
    
    (print {event: "inspection-completed", inspection-id: inspection-id, compliance-met: regulatory-met})
    (ok final-status)
  )
)

;; Update protocol status
(define-public (update-protocol-status (protocol-id uint) (new-status uint))
  (let (
    (protocol (unwrap! (map-get? inspection-protocols {protocol-id: protocol-id}) ERR-PROTOCOL-NOT-FOUND))
  )
    (asserts! (is-protocol-authorized protocol-id tx-sender) ERR-UNAUTHORIZED)
    (asserts! (<= new-status u3) ERR-INVALID-PARAMETERS)
    
    ;; Update protocol status
    (map-set inspection-protocols
      {protocol-id: protocol-id}
      (merge protocol {
        status: new-status,
        last-updated: stacks-block-height
      })
    )
    
    (print {event: "protocol-status-updated", protocol-id: protocol-id, new-status: new-status})
    (ok true)
  )
)

;; Read-only functions

;; Get protocol details
(define-read-only (get-protocol (protocol-id uint))
  (map-get? inspection-protocols {protocol-id: protocol-id})
)

;; Get inspection details
(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections {inspection-id: inspection-id})
)

;; Get test result details
(define-read-only (get-test-result (inspection-id uint) (test-id uint))
  (map-get? test-results {inspection-id: inspection-id, test-id: test-id})
)

;; Get compliance verification
(define-read-only (get-compliance-verification (inspection-id uint))
  (map-get? compliance-verifications {inspection-id: inspection-id})
)

;; Get inspector credentials
(define-read-only (get-inspector-credentials (inspector principal))
  (map-get? inspector-credentials {inspector: inspector})
)

;; Get quality metrics for facility and period
(define-read-only (get-quality-metrics (facility (string-ascii 200)) (period uint))
  (map-get? quality-metrics {facility: facility, period: period})
)

;; Get total protocols count
(define-read-only (get-total-protocols)
  (var-get protocol-counter)
)

;; Get total inspections count
(define-read-only (get-total-inspections)
  (var-get inspection-counter)
)

;; Check if inspector is certified and active
(define-read-only (is-inspector-certified (inspector principal))
  (is-inspector-authorized inspector)
)

