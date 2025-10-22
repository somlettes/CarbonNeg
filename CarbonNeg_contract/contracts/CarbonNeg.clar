;; title: CarbonNeg
;; version: 1.0.0
;; summary: Carbon removal synthetic covering direct air capture, mineralization tech, and negative emissions solutions
;; description: A smart contract for tracking, verifying, and trading carbon removal credits from various negative emissions technologies

;; traits
;;

;; token definitions
;; Carbon Removal Credit Token (CRC)
(define-fungible-token carbon-removal-credit)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-project-not-found (err u103))
(define-constant err-project-not-active (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-already-verified (err u106))
(define-constant err-not-verified (err u107))
(define-constant err-invalid-tech-type (err u108))

;; Technology types
(define-constant tech-direct-air-capture u1)
(define-constant tech-mineralization u2)
(define-constant tech-biochar u3)
(define-constant tech-ocean-alkalinity u4)
(define-constant tech-enhanced-weathering u5)

;; data vars
;;
(define-data-var next-project-id uint u1)
(define-data-var total-carbon-removed uint u0)
(define-data-var total-verified-credits uint u0)

;; data maps
;;

;; Carbon removal projects
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    tech-type: uint,
    location: (string-ascii 100),
    total-removed: uint,
    verified-amount: uint,
    is-active: bool,
    created-at: uint
  }
)

;; Verifiers authorized to verify carbon removal
(define-map authorized-verifiers
  { verifier: principal }
  { is-authorized: bool }
)

;; Project verification records
(define-map verification-records
  { project-id: uint, verification-id: uint }
  {
    verifier: principal,
    amount: uint,
    verified-at: uint,
    metadata: (string-ascii 256)
  }
)

;; Track next verification ID per project
(define-map project-verification-counter
  { project-id: uint }
  { next-verification-id: uint }
)

;; Credit retirements (permanent removal from circulation)
(define-map credit-retirements
  { retirement-id: uint }
  {
    retiree: principal,
    amount: uint,
    project-id: uint,
    retired-at: uint,
    reason: (string-ascii 256)
  }
)

(define-data-var next-retirement-id uint u1)

;; public functions
;;

;; Register a new carbon removal project
(define-public (register-project (name (string-ascii 100)) (tech-type uint) (location (string-ascii 100)))
  (let
    (
      (project-id (var-get next-project-id))
    )
    ;; Validate tech type
    (asserts! (or (is-eq tech-type tech-direct-air-capture)
                  (is-eq tech-type tech-mineralization)
                  (is-eq tech-type tech-biochar)
                  (is-eq tech-type tech-ocean-alkalinity)
                  (is-eq tech-type tech-enhanced-weathering))
              err-invalid-tech-type)

    ;; Create project record
    (map-set projects
      { project-id: project-id }
      {
        owner: tx-sender,
        name: name,
        tech-type: tech-type,
        location: location,
        total-removed: u0,
        verified-amount: u0,
        is-active: true,
        created-at: stacks-block-height
      }
    )

    ;; Initialize verification counter for this project
    (map-set project-verification-counter
      { project-id: project-id }
      { next-verification-id: u1 }
    )

    ;; Increment project counter
    (var-set next-project-id (+ project-id u1))

    (ok project-id)
  )
)

;; Authorize a verifier (contract owner only)
(define-public (authorize-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers
      { verifier: verifier }
      { is-authorized: true }
    ))
  )
)

;; Revoke verifier authorization (contract owner only)
(define-public (revoke-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers
      { verifier: verifier }
      { is-authorized: false }
    ))
  )
)

;; Verify carbon removal and mint credits (authorized verifiers only)
(define-public (verify-and-mint (project-id uint) (amount uint) (metadata (string-ascii 256)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (verifier-auth (default-to { is-authorized: false } (map-get? authorized-verifiers { verifier: tx-sender })))
      (verification-counter (unwrap! (map-get? project-verification-counter { project-id: project-id }) err-project-not-found))
      (verification-id (get next-verification-id verification-counter))
    )
    ;; Validate verifier is authorized
    (asserts! (get is-authorized verifier-auth) err-not-authorized)

    ;; Validate project is active
    (asserts! (get is-active project) err-project-not-active)

    ;; Validate amount
    (asserts! (> amount u0) err-invalid-amount)

    ;; Record verification
    (map-set verification-records
      { project-id: project-id, verification-id: verification-id }
      {
        verifier: tx-sender,
        amount: amount,
        verified-at: stacks-block-height,
        metadata: metadata
      }
    )

    ;; Update verification counter
    (map-set project-verification-counter
      { project-id: project-id }
      { next-verification-id: (+ verification-id u1) }
    )

    ;; Update project stats
    (map-set projects
      { project-id: project-id }
      (merge project {
        verified-amount: (+ (get verified-amount project) amount)
      })
    )

    ;; Mint credits to project owner
    (try! (ft-mint? carbon-removal-credit amount (get owner project)))

    ;; Update global stats
    (var-set total-verified-credits (+ (var-get total-verified-credits) amount))

    (ok verification-id)
  )
)

;; Update project removal data (project owner only)
(define-public (update-removal-data (project-id uint) (additional-amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    ;; Validate caller is project owner
    (asserts! (is-eq tx-sender (get owner project)) err-not-authorized)

    ;; Validate amount
    (asserts! (> additional-amount u0) err-invalid-amount)

    ;; Update project
    (map-set projects
      { project-id: project-id }
      (merge project {
        total-removed: (+ (get total-removed project) additional-amount)
      })
    )

    ;; Update global total
    (var-set total-carbon-removed (+ (var-get total-carbon-removed) additional-amount))

    (ok true)
  )
)

;; Transfer carbon credits
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? carbon-removal-credit amount sender recipient))
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

;; Retire carbon credits (permanent removal from circulation)
(define-public (retire-credits (amount uint) (project-id uint) (reason (string-ascii 256)))
  (let
    (
      (retirement-id (var-get next-retirement-id))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    ;; Validate amount
    (asserts! (> amount u0) err-invalid-amount)

    ;; Burn the credits
    (try! (ft-burn? carbon-removal-credit amount tx-sender))

    ;; Record retirement
    (map-set credit-retirements
      { retirement-id: retirement-id }
      {
        retiree: tx-sender,
        amount: amount,
        project-id: project-id,
        retired-at: stacks-block-height,
        reason: reason
      }
    )

    ;; Increment retirement counter
    (var-set next-retirement-id (+ retirement-id u1))

    (ok retirement-id)
  )
)

;; Deactivate a project (project owner only)
(define-public (deactivate-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-not-authorized)

    (ok (map-set projects
      { project-id: project-id }
      (merge project { is-active: false })
    ))
  )
)

;; Reactivate a project (project owner only)
(define-public (reactivate-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-not-authorized)

    (ok (map-set projects
      { project-id: project-id }
      (merge project { is-active: true })
    ))
  )
)

;; read only functions
;;

;; Get project details
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get verification record
(define-read-only (get-verification (project-id uint) (verification-id uint))
  (ok (map-get? verification-records { project-id: project-id, verification-id: verification-id }))
)

;; Get retirement record
(define-read-only (get-retirement (retirement-id uint))
  (ok (map-get? credit-retirements { retirement-id: retirement-id }))
)

;; Check if a principal is an authorized verifier
(define-read-only (is-authorized-verifier (verifier principal))
  (default-to false (get is-authorized (map-get? authorized-verifiers { verifier: verifier })))
)

;; Get credit balance
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance carbon-removal-credit account))
)

;; Get total supply of credits
(define-read-only (get-total-supply)
  (ok (ft-get-supply carbon-removal-credit))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-projects: (- (var-get next-project-id) u1),
    total-carbon-removed: (var-get total-carbon-removed),
    total-verified-credits: (var-get total-verified-credits),
    total-supply: (ft-get-supply carbon-removal-credit)
  })
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Get technology type name
(define-read-only (get-tech-type-name (tech-type uint))
  (ok (if (is-eq tech-type tech-direct-air-capture)
    "Direct Air Capture"
    (if (is-eq tech-type tech-mineralization)
      "Mineralization"
      (if (is-eq tech-type tech-biochar)
        "Biochar"
        (if (is-eq tech-type tech-ocean-alkalinity)
          "Ocean Alkalinity Enhancement"
          (if (is-eq tech-type tech-enhanced-weathering)
            "Enhanced Weathering"
            "Unknown"
          )
        )
      )
    )
  ))
)

;; private functions
;;
