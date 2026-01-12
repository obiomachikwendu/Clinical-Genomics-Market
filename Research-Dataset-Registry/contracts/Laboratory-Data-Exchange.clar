;; Genomic Data Marketplace - Decentralized Platform for Research Dataset Trading
;; 
;; This smart contract facilitates secure, transparent exchange of genomic research datasets
;; between data contributors and research institutions. It provides privacy-preserving mechanisms,
;; quality verification, dynamic pricing, reputation management, and automated payment distribution
;; to enable collaborative genomic research while protecting data ownership and participant privacy.

;; Administrative principal established at deployment
(define-constant contract-administrator tx-sender)

;; Platform fee configuration limits
(define-constant initial-platform-fee-percentage u8)
(define-constant maximum-platform-fee-percentage u25)

;; Dataset pricing boundaries in microSTX
(define-constant minimum-acceptable-dataset-price u1000)

;; Quality rating scale boundaries
(define-constant minimum-quality-rating u1)
(define-constant maximum-quality-rating u5)

;; Dataset identification constraints
(define-constant maximum-allowed-dataset-identifier u99999999)

;; String length validation constants
(define-constant minimum-string-length u1)
(define-constant maximum-metadata-uri-length u512)
(define-constant maximum-category-name-length u100)
(define-constant maximum-access-tier-name-length u30)
(define-constant maximum-sequencing-technology-length u150)
(define-constant maximum-research-purpose-length u300)
(define-constant maximum-review-content-length u1000)
(define-constant maximum-research-focus-length u100)
(define-constant maximum-institution-name-length u200)

;; Error codes for operation failures
(define-constant ERR-UNAUTHORIZED-ACCESS (err u200))
(define-constant ERR-RESOURCE-NOT-FOUND (err u201))
(define-constant ERR-OPERATION-FORBIDDEN (err u202))
(define-constant ERR-INSUFFICIENT-PAYMENT-AMOUNT (err u203))
(define-constant ERR-DUPLICATE-IDENTIFIER (err u204))
(define-constant ERR-INVALID-PRICE-VALUE (err u205))
(define-constant ERR-DATASET-UNAVAILABLE (err u206))
(define-constant ERR-ACCESS-ALREADY-GRANTED (err u207))
(define-constant ERR-INVALID-INPUT-PARAMETER (err u208))
(define-constant ERR-MARKETPLACE-SUSPENDED (err u209))
(define-constant ERR-INVALID-RATING-VALUE (err u210))
(define-constant ERR-NO-DATASET-ACCESS (err u211))
(define-constant ERR-INVALID-IDENTIFIER-VALUE (err u212))
(define-constant ERR-TEXT-LENGTH-VIOLATION (err u213))
(define-constant ERR-INVALID-HASH-FORMAT (err u214))
(define-constant ERR-INVALID-PRINCIPAL-ADDRESS (err u215))

;; Platform operational state variables
(define-data-var is-marketplace-operational bool true)
(define-data-var platform-fee-percentage uint initial-platform-fee-percentage)
(define-data-var next-available-dataset-identifier uint u1000)
(define-data-var total-platform-transactions uint u0)
(define-data-var accumulated-platform-revenue uint u0)

;; Registry of genomic datasets with comprehensive metadata
(define-map genomic-datasets
    { dataset-identifier: uint }
    {
        dataset-owner: principal,
        cryptographic-data-hash: (buff 32),
        metadata-resource-uri: (string-ascii 512),
        access-price: uint,
        dataset-category: (string-ascii 100),
        access-permission-tier: (string-ascii 30),
        is-currently-available: bool,
        registration-block-height: uint,
        total-purchase-count: uint,
        platform-verified-status: bool,
        genomic-sample-count: uint,
        sequencing-technology-used: (string-ascii 150)
    }
)

;; User account profiles for contributors and researchers
(define-map user-account-profiles
    { account-principal: principal }
    {
        account-reputation-score: uint,
        total-datasets-registered: uint,
        total-datasets-acquired: uint,
        institution-verification-status: bool,
        account-creation-block-height: uint,
        cumulative-earnings-amount: uint,
        primary-research-focus: (string-ascii 100),
        affiliated-institution-name: (string-ascii 200)
    }
)

;; Dataset access permissions and grants
(define-map dataset-access-permissions
    { dataset-identifier: uint, researcher-principal: principal }
    {
        permission-granted-block-height: uint,
        is-permission-active: bool,
        payment-transaction-amount: uint,
        access-expiration-block-height: (optional uint),
        stated-research-purpose: (string-ascii 300)
    }
)

;; Quality reviews and ratings for datasets
(define-map dataset-quality-reviews
    { dataset-identifier: uint, reviewer-principal: principal }
    {
        quality-rating-score: uint,
        review-text-content: (string-utf8 1000),
        review-submission-block-height: uint,
        reviewer-verification-status: bool,
        review-helpfulness-score: uint
    }
)

;; Performance analytics for datasets
(define-map dataset-performance-metrics
    { dataset-identifier: uint }
    {
        cumulative-revenue-generated: uint,
        average-quality-rating: uint,
        total-review-submissions: uint,
        last-activity-block-height: uint,
        popularity-metric-score: uint
    }
)

;; Validates dataset identifier within acceptable range
(define-private (validate-dataset-identifier (identifier uint))
    (and (> identifier u0) (<= identifier maximum-allowed-dataset-identifier))
)

;; Validates metadata URI length requirements
(define-private (validate-metadata-uri-format (uri-string (string-ascii 512)))
    (and 
        (>= (len uri-string) minimum-string-length) 
        (<= (len uri-string) maximum-metadata-uri-length)
    )
)

;; Validates category name length
(define-private (validate-category-name-format (category-string (string-ascii 100)))
    (and 
        (>= (len category-string) minimum-string-length) 
        (<= (len category-string) maximum-category-name-length)
    )
)

;; Validates access tier name format
(define-private (validate-access-tier-format (tier-string (string-ascii 30)))
    (and 
        (>= (len tier-string) minimum-string-length) 
        (<= (len tier-string) maximum-access-tier-name-length)
    )
)

;; Validates sequencing technology description length
(define-private (validate-sequencing-technology-format (technology-string (string-ascii 150)))
    (and 
        (>= (len technology-string) minimum-string-length) 
        (<= (len technology-string) maximum-sequencing-technology-length)
    )
)

;; Validates research purpose statement length
(define-private (validate-research-purpose-format (purpose-string (string-ascii 300)))
    (and 
        (>= (len purpose-string) minimum-string-length) 
        (<= (len purpose-string) maximum-research-purpose-length)
    )
)

;; Validates review content length
(define-private (validate-review-content-format (review-text (string-utf8 1000)))
    (and 
        (>= (len review-text) minimum-string-length) 
        (<= (len review-text) maximum-review-content-length)
    )
)

;; Validates cryptographic hash is exactly 32 bytes
(define-private (validate-cryptographic-hash-format (hash-buffer (buff 32)))
    (is-eq (len hash-buffer) u32)
)

;; Validates principal address legitimacy
(define-private (validate-principal-address (address-principal principal))
    (and 
        (not (is-eq address-principal 'SP000000000000000000002Q6VF78))
        (not (is-eq address-principal tx-sender))
    )
)

;; Verifies transaction sender is contract administrator
(define-private (verify-administrator-privileges)
    (is-eq tx-sender contract-administrator)
)

;; Checks marketplace operational status
(define-private (check-marketplace-operational-status)
    (var-get is-marketplace-operational)
)

;; Validates price meets minimum requirements
(define-private (validate-price-amount (price-value uint))
    (>= price-value minimum-acceptable-dataset-price)
)

;; Validates quality rating within acceptable bounds
(define-private (validate-quality-rating (rating-value uint))
    (and 
        (>= rating-value minimum-quality-rating) 
        (<= rating-value maximum-quality-rating)
    )
)

;; Initializes user profile if not already existing
(define-private (initialize-user-profile (user-principal principal))
    (match (map-get? user-account-profiles { account-principal: user-principal })
        existing-profile (ok true)
        (begin
            (map-set user-account-profiles
                { account-principal: user-principal }
                {
                    account-reputation-score: u750,
                    total-datasets-registered: u0,
                    total-datasets-acquired: u0,
                    institution-verification-status: false,
                    account-creation-block-height: block-height,
                    cumulative-earnings-amount: u0,
                    primary-research-focus: "general-genomics",
                    affiliated-institution-name: "independent-researcher"
                }
            )
            (ok true)
        )
    )
)

;; Registers new genomic dataset in the marketplace
(define-public (register-genomic-dataset
    (data-hash (buff 32))
    (metadata-uri (string-ascii 512))
    (dataset-price uint)
    (dataset-category (string-ascii 100))
    (access-tier (string-ascii 30))
    (sample-count uint)
    (sequencing-technology (string-ascii 150))
    (research-purpose (string-ascii 300))
)
    (let (
        (new-dataset-identifier (var-get next-available-dataset-identifier))
        (calculated-fee-amount (/ (* dataset-price (var-get platform-fee-percentage)) u100))
    )
        (asserts! (check-marketplace-operational-status) ERR-MARKETPLACE-SUSPENDED)
        (asserts! (validate-price-amount dataset-price) ERR-INVALID-PRICE-VALUE)
        (asserts! (validate-cryptographic-hash-format data-hash) ERR-INVALID-HASH-FORMAT)
        (asserts! (validate-metadata-uri-format metadata-uri) ERR-TEXT-LENGTH-VIOLATION)
        (asserts! (validate-category-name-format dataset-category) ERR-TEXT-LENGTH-VIOLATION)
        (asserts! (validate-access-tier-format access-tier) ERR-TEXT-LENGTH-VIOLATION)
        (asserts! (validate-sequencing-technology-format sequencing-technology) ERR-TEXT-LENGTH-VIOLATION)
        (asserts! (validate-research-purpose-format research-purpose) ERR-TEXT-LENGTH-VIOLATION)
        (asserts! (> sample-count u0) ERR-INVALID-INPUT-PARAMETER)
        
        (unwrap-panic (initialize-user-profile tx-sender))
        
        (map-set genomic-datasets
            { dataset-identifier: new-dataset-identifier }
            {
                dataset-owner: tx-sender,
                cryptographic-data-hash: data-hash,
                metadata-resource-uri: metadata-uri,
                access-price: dataset-price,
                dataset-category: dataset-category,
                access-permission-tier: access-tier,
                is-currently-available: true,
                registration-block-height: block-height,
                total-purchase-count: u0,
                platform-verified-status: false,
                genomic-sample-count: sample-count,
                sequencing-technology-used: sequencing-technology
            }
        )
        
        (map-set dataset-performance-metrics
            { dataset-identifier: new-dataset-identifier }
            {
                cumulative-revenue-generated: u0,
                average-quality-rating: u0,
                total-review-submissions: u0,
                last-activity-block-height: u0,
                popularity-metric-score: u100
            }
        )
        
        (match (map-get? user-account-profiles { account-principal: tx-sender })
            existing-profile
            (map-set user-account-profiles
                { account-principal: tx-sender }
                (merge existing-profile { 
                    total-datasets-registered: (+ (get total-datasets-registered existing-profile) u1) 
                })
            )
            false
        )
        
        (var-set next-available-dataset-identifier (+ new-dataset-identifier u1))
        (ok new-dataset-identifier)
    )
)

;; Updates dataset pricing by authorized owner
(define-public (modify-dataset-price (dataset-identifier uint) (updated-price uint))
    (let (
        (dataset-record (unwrap! (map-get? genomic-datasets { dataset-identifier: dataset-identifier }) ERR-RESOURCE-NOT-FOUND))
    )
        (asserts! (check-marketplace-operational-status) ERR-MARKETPLACE-SUSPENDED)
        (asserts! (validate-dataset-identifier dataset-identifier) ERR-INVALID-IDENTIFIER-VALUE)
        (asserts! (is-eq tx-sender (get dataset-owner dataset-record)) ERR-OPERATION-FORBIDDEN)
        (asserts! (validate-price-amount updated-price) ERR-INVALID-PRICE-VALUE)
        
        (map-set genomic-datasets
            { dataset-identifier: dataset-identifier }
            (merge dataset-record { access-price: updated-price })
        )
        (ok true)
    )
)

;; Toggles dataset availability for purchase
(define-public (modify-dataset-availability (dataset-identifier uint))
    (let (
        (dataset-record (unwrap! (map-get? genomic-datasets { dataset-identifier: dataset-identifier }) ERR-RESOURCE-NOT-FOUND))
    )
        (asserts! (validate-dataset-identifier dataset-identifier) ERR-INVALID-IDENTIFIER-VALUE)
        (asserts! (is-eq tx-sender (get dataset-owner dataset-record)) ERR-OPERATION-FORBIDDEN)
        
        (map-set genomic-datasets
            { dataset-identifier: dataset-identifier }
            (merge dataset-record { is-currently-available: (not (get is-currently-available dataset-record)) })
        )
        (ok true)
    )
)

;; Processes dataset access purchase with payment distribution
(define-public (acquire-dataset-access 
    (dataset-identifier uint)
    (research-purpose (string-ascii 300))
)
    (let (
        (dataset-record (unwrap! (map-get? genomic-datasets { dataset-identifier: dataset-identifier }) ERR-RESOURCE-NOT-FOUND))
        (total-payment-amount (get access-price dataset-record))
        (platform-fee-amount (/ (* total-payment-amount (var-get platform-fee-percentage)) u100))
        (owner-payment-amount (- total-payment-amount platform-fee-amount))
        (dataset-owner-principal (get dataset-owner dataset-record))
    )
        (asserts! (check-marketplace-operational-status) ERR-MARKETPLACE-SUSPENDED)
        (asserts! (validate-dataset-identifier dataset-identifier) ERR-INVALID-IDENTIFIER-VALUE)
        (asserts! (validate-research-purpose-format research-purpose) ERR-TEXT-LENGTH-VIOLATION)
        (asserts! (get is-currently-available dataset-record) ERR-DATASET-UNAVAILABLE)
        (asserts! (not (is-eq tx-sender dataset-owner-principal)) ERR-OPERATION-FORBIDDEN)
        (asserts! 
            (is-none (map-get? dataset-access-permissions { dataset-identifier: dataset-identifier, researcher-principal: tx-sender })) 
            ERR-ACCESS-ALREADY-GRANTED
        )
        
        (unwrap-panic (initialize-user-profile tx-sender))
        
        (try! (stx-transfer? owner-payment-amount tx-sender dataset-owner-principal))
        (try! (stx-transfer? platform-fee-amount tx-sender contract-administrator))
        
        (map-set dataset-access-permissions
            { dataset-identifier: dataset-identifier, researcher-principal: tx-sender }
            {
                permission-granted-block-height: block-height,
                is-permission-active: true,
                payment-transaction-amount: total-payment-amount,
                access-expiration-block-height: none,
                stated-research-purpose: research-purpose
            }
        )
        
        (map-set genomic-datasets
            { dataset-identifier: dataset-identifier }
            (merge dataset-record { total-purchase-count: (+ (get total-purchase-count dataset-record) u1) })
        )
        
        (match (map-get? user-account-profiles { account-principal: dataset-owner-principal })
            owner-profile
            (map-set user-account-profiles
                { account-principal: dataset-owner-principal }
                (merge owner-profile { 
                    cumulative-earnings-amount: (+ (get cumulative-earnings-amount owner-profile) owner-payment-amount) 
                })
            )
            false
        )
        
        (match (map-get? user-account-profiles { account-principal: tx-sender })
            buyer-profile
            (map-set user-account-profiles
                { account-principal: tx-sender }
                (merge buyer-profile { 
                    total-datasets-acquired: (+ (get total-datasets-acquired buyer-profile) u1) 
                })
            )
            false
        )
        
        (var-set total-platform-transactions (+ (var-get total-platform-transactions) u1))
        (var-set accumulated-platform-revenue (+ (var-get accumulated-platform-revenue) platform-fee-amount))
        
        (match (map-get? dataset-performance-metrics { dataset-identifier: dataset-identifier })
            performance-stats
            (map-set dataset-performance-metrics
                { dataset-identifier: dataset-identifier }
                (merge performance-stats {
                    cumulative-revenue-generated: (+ (get cumulative-revenue-generated performance-stats) total-payment-amount),
                    last-activity-block-height: block-height,
                    popularity-metric-score: (+ (get popularity-metric-score performance-stats) u10)
                })
            )
            false
        )
        
        (ok true)
    )
)

;; Submits quality review for acquired dataset
(define-public (submit-dataset-quality-review
    (dataset-identifier uint)
    (quality-rating uint)
    (review-content (string-utf8 1000))
)
    (let (
        (reviewer-profile (unwrap! (map-get? user-account-profiles { account-principal: tx-sender }) ERR-OPERATION-FORBIDDEN))
    )
        (asserts! (check-marketplace-operational-status) ERR-MARKETPLACE-SUSPENDED)
        (asserts! (validate-dataset-identifier dataset-identifier) ERR-INVALID-IDENTIFIER-VALUE)
        (asserts! (validate-quality-rating quality-rating) ERR-INVALID-RATING-VALUE)
        (asserts! (validate-review-content-format review-content) ERR-TEXT-LENGTH-VIOLATION)
        (asserts! 
            (is-some (map-get? dataset-access-permissions { dataset-identifier: dataset-identifier, researcher-principal: tx-sender }))
            ERR-NO-DATASET-ACCESS
        )
        (asserts! 
            (is-some (map-get? genomic-datasets { dataset-identifier: dataset-identifier })) 
            ERR-RESOURCE-NOT-FOUND
        )
        
        (map-set dataset-quality-reviews
            { dataset-identifier: dataset-identifier, reviewer-principal: tx-sender }
            {
                quality-rating-score: quality-rating,
                review-text-content: review-content,
                review-submission-block-height: block-height,
                reviewer-verification-status: (get institution-verification-status reviewer-profile),
                review-helpfulness-score: u0
            }
        )
        
        (match (map-get? dataset-performance-metrics { dataset-identifier: dataset-identifier })
            performance-stats
            (let (
                (updated-review-count (+ (get total-review-submissions performance-stats) u1))
                (current-average-rating (get average-quality-rating performance-stats))
                (calculated-new-average (/ (+ (* current-average-rating (get total-review-submissions performance-stats)) quality-rating) updated-review-count))
            )
                (map-set dataset-performance-metrics
                    { dataset-identifier: dataset-identifier }
                    (merge performance-stats {
                        average-quality-rating: calculated-new-average,
                        total-review-submissions: updated-review-count
                    })
                )
            )
            false
        )
        
        (ok true)
    )
)

;; Verifies institutional affiliation for user account
(define-public (grant-institution-verification (user-principal principal))
    (let (
        (user-profile (unwrap! (map-get? user-account-profiles { account-principal: user-principal }) ERR-RESOURCE-NOT-FOUND))
    )
        (asserts! (verify-administrator-privileges) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-principal-address user-principal) ERR-INVALID-PRINCIPAL-ADDRESS)
        
        (map-set user-account-profiles
            { account-principal: user-principal }
            (merge user-profile { institution-verification-status: true })
        )
        (ok true)
    )
)

;; Adjusts platform fee percentage within limits
(define-public (update-platform-fee-percentage (updated-fee-percentage uint))
    (begin
        (asserts! (verify-administrator-privileges) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (<= updated-fee-percentage maximum-platform-fee-percentage) ERR-INVALID-INPUT-PARAMETER)
        
        (var-set platform-fee-percentage updated-fee-percentage)
        (ok true)
    )
)

;; Suspends or resumes marketplace operations
(define-public (toggle-marketplace-operational-status)
    (begin
        (asserts! (verify-administrator-privileges) ERR-UNAUTHORIZED-ACCESS)
        
        (var-set is-marketplace-operational (not (var-get is-marketplace-operational)))
        (ok true)
    )
)

;; Grants platform verification to dataset
(define-public (grant-dataset-platform-verification (dataset-identifier uint))
    (let (
        (dataset-record (unwrap! (map-get? genomic-datasets { dataset-identifier: dataset-identifier }) ERR-RESOURCE-NOT-FOUND))
    )
        (asserts! (verify-administrator-privileges) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-dataset-identifier dataset-identifier) ERR-INVALID-IDENTIFIER-VALUE)
        
        (map-set genomic-datasets
            { dataset-identifier: dataset-identifier }
            (merge dataset-record { platform-verified-status: true })
        )
        (ok true)
    )
)

;; Retrieves complete dataset information
(define-read-only (get-dataset-information (dataset-identifier uint))
    (map-get? genomic-datasets { dataset-identifier: dataset-identifier })
)

;; Retrieves user account profile
(define-read-only (get-user-profile (user-principal principal))
    (map-get? user-account-profiles { account-principal: user-principal })
)

;; Verifies dataset access status for researcher
(define-read-only (verify-dataset-access-status (dataset-identifier uint) (researcher-principal principal))
    (is-some (map-get? dataset-access-permissions { dataset-identifier: dataset-identifier, researcher-principal: researcher-principal }))
)

;; Retrieves access permission details
(define-read-only (get-access-permission-details (dataset-identifier uint) (researcher-principal principal))
    (map-get? dataset-access-permissions { dataset-identifier: dataset-identifier, researcher-principal: researcher-principal })
)

;; Retrieves dataset quality review
(define-read-only (get-quality-review-details (dataset-identifier uint) (reviewer-principal principal))
    (map-get? dataset-quality-reviews { dataset-identifier: dataset-identifier, reviewer-principal: reviewer-principal })
)

;; Retrieves dataset performance analytics
(define-read-only (get-dataset-performance-analytics (dataset-identifier uint))
    (map-get? dataset-performance-metrics { dataset-identifier: dataset-identifier })
)

;; Returns current platform fee percentage
(define-read-only (get-current-platform-fee-percentage)
    (var-get platform-fee-percentage)
)

;; Returns next available dataset identifier
(define-read-only (get-next-dataset-identifier)
    (var-get next-available-dataset-identifier)
)

;; Checks current marketplace operational status
(define-read-only (get-marketplace-operational-status)
    (var-get is-marketplace-operational)
)

;; Returns contract administrator principal
(define-read-only (get-contract-administrator)
    contract-administrator
)

;; Retrieves comprehensive platform statistics
(define-read-only (get-comprehensive-platform-statistics)
    {
        total-transactions: (var-get total-platform-transactions),
        accumulated-revenue: (var-get accumulated-platform-revenue),
        current-fee-percentage: (var-get platform-fee-percentage),
        next-dataset-id: (var-get next-available-dataset-identifier),
        is-operational: (var-get is-marketplace-operational)
    }
)