;; Accessibility Compliance Contract
;; Ensures playgrounds meet ADA requirements for disabled children

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-COMPLIANCE-LEVEL (err u501))
(define-constant ERR-AUDIT-NOT-FOUND (err u502))
(define-constant ERR-FEATURE-NOT-FOUND (err u503))
(define-constant ERR-INVALID-FEATURE-TYPE (err u504))

;; Data Variables
(define-data-var next-audit-id uint u1)
(define-data-var next-feature-id uint u1)

;; Data Maps
(define-map accessibility-audits
  { audit-id: uint }
  {
    playground-id: uint,
    auditor: principal,
    audit-date: uint,
    overall-compliance: uint,
    ada-compliant: bool,
    accessibility-features: (list 10 uint),
    deficiencies: (string-ascii 500),
    recommendations: (string-ascii 500),
    next-audit-due: uint,
    certification-valid: bool
  }
)

(define-map accessibility-features
  { feature-id: uint }
  {
    playground-id: uint,
    feature-type: (string-ascii 50),
    feature-description: (string-ascii 200),
    installation-date: uint,
    compliance-level: uint,
    maintenance-required: bool,
    last-inspection: uint,
    is-functional: bool
  }
)

(define-map authorized-auditors
  { auditor: principal }
  {
    name: (string-ascii 100),
    organization: (string-ascii 100),
    ada-certification: (string-ascii 100),
    authorized-date: uint,
    is-active: bool
  }
)

(define-map ada-requirements
  { requirement-code: (string-ascii 50) }
  {
    requirement-name: (string-ascii 100),
    description: (string-ascii 300),
    compliance-criteria: (string-ascii 300),
    mandatory: bool,
    section-reference: (string-ascii 50)
  }
)

(define-map playground-accessibility-status
  { playground-id: uint }
  {
    last-audit-id: (optional uint),
    current-compliance-level: uint,
    ada-certified: bool,
    certification-date: uint,
    certification-expires: uint,
    total-features: uint,
    functional-features: uint
  }
)

;; Authorization Functions
(define-public (authorize-auditor
  (auditor principal)
  (name (string-ascii 100))
  (organization (string-ascii 100))
  (ada-certification (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-auditors
      { auditor: auditor }
      {
        name: name,
        organization: organization,
        ada-certification: ada-certification,
        authorized-date: block-height,
        is-active: true
      }
    ))
  )
)

;; ADA Requirements Management
(define-public (add-ada-requirement
  (requirement-code (string-ascii 50))
  (requirement-name (string-ascii 100))
  (description (string-ascii 300))
  (compliance-criteria (string-ascii 300))
  (mandatory bool)
  (section-reference (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set ada-requirements
      { requirement-code: requirement-code }
      {
        requirement-name: requirement-name,
        description: description,
        compliance-criteria: compliance-criteria,
        mandatory: mandatory,
        section-reference: section-reference
      }
    ))
  )
)

;; Accessibility Feature Management
(define-public (register-accessibility-feature
  (playground-id uint)
  (feature-type (string-ascii 50))
  (feature-description (string-ascii 200))
  (compliance-level uint))
  (let
    (
      (feature-id (var-get next-feature-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= compliance-level u1) (<= compliance-level u5)) ERR-INVALID-COMPLIANCE-LEVEL)
    (begin
      (map-set accessibility-features
        { feature-id: feature-id }
        {
          playground-id: playground-id,
          feature-type: feature-type,
          feature-description: feature-description,
          installation-date: block-height,
          compliance-level: compliance-level,
          maintenance-required: false,
          last-inspection: block-height,
          is-functional: true
        }
      )
      (var-set next-feature-id (+ feature-id u1))
      (ok feature-id)
    )
  )
)

;; Audit Functions
(define-public (conduct-accessibility-audit
  (playground-id uint)
  (overall-compliance uint)
  (accessibility-features-list (list 10 uint))
  (deficiencies (string-ascii 500))
  (recommendations (string-ascii 500)))
  (let
    (
      (audit-id (var-get next-audit-id))
      (auditor tx-sender)
      (ada-compliant (>= overall-compliance u4))
    )
    (asserts! (is-some (map-get? authorized-auditors { auditor: auditor })) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= overall-compliance u1) (<= overall-compliance u5)) ERR-INVALID-COMPLIANCE-LEVEL)

    (match (map-get? authorized-auditors { auditor: auditor })
      auditor-data
      (if (get is-active auditor-data)
        (begin
          (map-set accessibility-audits
            { audit-id: audit-id }
            {
              playground-id: playground-id,
              auditor: auditor,
              audit-date: block-height,
              overall-compliance: overall-compliance,
              ada-compliant: ada-compliant,
              accessibility-features: accessibility-features-list,
              deficiencies: deficiencies,
              recommendations: recommendations,
              next-audit-due: (+ block-height u8760), ;; ~2 months
              certification-valid: ada-compliant
            }
          )
          (map-set playground-accessibility-status
            { playground-id: playground-id }
            {
              last-audit-id: (some audit-id),
              current-compliance-level: overall-compliance,
              ada-certified: ada-compliant,
              certification-date: block-height,
              certification-expires: (+ block-height u26280), ;; ~6 months
              total-features: (len accessibility-features-list),
              functional-features: (len accessibility-features-list) ;; Simplified
            }
          )
          (var-set next-audit-id (+ audit-id u1))
          (ok audit-id)
        )
        ERR-NOT-AUTHORIZED
      )
      ERR-NOT-AUTHORIZED
    )
  )
)

(define-public (update-feature-status
  (feature-id uint)
  (maintenance-required bool)
  (is-functional bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (match (map-get? accessibility-features { feature-id: feature-id })
      feature-data
      (ok (map-set accessibility-features
        { feature-id: feature-id }
        (merge feature-data {
          maintenance-required: maintenance-required,
          is-functional: is-functional,
          last-inspection: block-height
        })
      ))
      ERR-FEATURE-NOT-FOUND
    )
  )
)

;; Read-only Functions
(define-read-only (get-audit (audit-id uint))
  (map-get? accessibility-audits { audit-id: audit-id })
)

(define-read-only (get-accessibility-feature (feature-id uint))
  (map-get? accessibility-features { feature-id: feature-id })
)

(define-read-only (get-playground-accessibility-status (playground-id uint))
  (map-get? playground-accessibility-status { playground-id: playground-id })
)

(define-read-only (is-ada-compliant (playground-id uint))
  (match (map-get? playground-accessibility-status { playground-id: playground-id })
    status-data (get ada-certified status-data)
    false
  )
)

(define-read-only (get-compliance-level (playground-id uint))
  (match (map-get? playground-accessibility-status { playground-id: playground-id })
    status-data (some (get current-compliance-level status-data))
    none
  )
)

(define-read-only (is-certification-expired (playground-id uint))
  (match (map-get? playground-accessibility-status { playground-id: playground-id })
    status-data (> block-height (get certification-expires status-data))
    true
  )
)

(define-read-only (get-auditor-info (auditor principal))
  (map-get? authorized-auditors { auditor: auditor })
)

(define-read-only (get-ada-requirement (requirement-code (string-ascii 50)))
  (map-get? ada-requirements { requirement-code: requirement-code })
)

(define-read-only (count-functional-features (playground-id uint))
  (match (map-get? playground-accessibility-status { playground-id: playground-id })
    status-data (some (get functional-features status-data))
    none
  )
)
