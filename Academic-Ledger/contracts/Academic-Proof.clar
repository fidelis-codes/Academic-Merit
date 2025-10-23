;; Scholarly Reputation Protocol
;; A decentralized blockchain-based system for tracking, validating, and incentivizing 
;; academic contributions through tokenized reputation. Enables peer review validation,
;; citation tracking, collaborative research rewards, and community-driven quality assessment
;; with cryptographic stake-based moderation mechanisms.

(define-fungible-token scholarly-reputation-points)

;; Error code definitions
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-INSUFFICIENT-TOKEN-BALANCE (err u101))
(define-constant ERR-INVALID-AMOUNT-VALUE (err u102))
(define-constant ERR-DUPLICATE-REVIEW-SUBMISSION (err u103))
(define-constant ERR-INSUFFICIENT-STAKE-AMOUNT (err u104))
(define-constant ERR-REVIEW-RECORD-NOT-FOUND (err u105))
(define-constant ERR-INVALID-RATING-VALUE (err u106))
(define-constant ERR-INVALID-RECIPIENT (err u107))
(define-constant ERR-INVALID-REVIEW-TEXT (err u108))

;; Configuration constants
(define-constant contract-deployer tx-sender)
(define-constant minimum-stake-required-for-reviews u1000)
(define-constant reward-amount-for-peer-reviews u100)
(define-constant reward-amount-for-citations u50)
(define-constant reward-amount-for-feedback u25)
(define-constant reward-amount-for-publications u200)
(define-constant reward-amount-for-collaborations u75)
(define-constant minimum-validators-for-consensus u3)
(define-constant maximum-validators-per-review u10)
(define-constant minimum-rating-value u1)
(define-constant maximum-rating-value u5)
(define-constant minimum-review-text-length u10)

;; System-wide state tracking
(define-data-var total-academic-contributions uint u0)
(define-data-var global-review-identifier-counter uint u0)

;; Academic contributor profile mapping
(define-map academic-contributor-profiles
  principal 
  {
    completed-peer-review-count: uint,
    received-citation-count: uint,
    provided-feedback-count: uint,
    published-work-count: uint,
    collaboration-participation-count: uint,
    accumulated-reputation-score: uint
  }
)

;; Publication review record mapping
(define-map scholarly-publication-reviews
  uint
  {
    reviewing-scholar: principal,
    quality-rating: uint,
    staked-token-amount: uint,
    review-commentary: (string-ascii 500),
    submission-block-height: uint,
    community-validated: bool
  }
)

;; User staking balance mapping
(define-map contributor-staked-balances
  principal
  uint
)

;; Review consensus tracking mapping
(define-map review-consensus-tracking
  uint
  {
    participating-validators: (list 10 principal),
    total-validation-count: uint,
    reached-consensus: bool
  }
)

;; Helper function to retrieve or initialize contributor profile
(define-private (get-or-initialize-contributor-profile (scholar-address principal))
  (default-to 
    {
      completed-peer-review-count: u0,
      received-citation-count: u0,
      provided-feedback-count: u0,
      published-work-count: u0,
      collaboration-participation-count: u0,
      accumulated-reputation-score: u0
    }
    (map-get? academic-contributor-profiles scholar-address)
  )
)

;; Helper function to validate recipient address
(define-private (is-valid-recipient (recipient principal))
  (not (is-eq recipient (as-contract tx-sender)))
)

;; Helper function to validate review text
(define-private (is-valid-review-text (text (string-ascii 500)))
  (>= (len text) minimum-review-text-length)
)

;; Administrative function to mint initial reputation tokens
(define-public (mint-initial-reputation-tokens (recipient-address principal) (token-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-deployer) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> token-amount u0) ERR-INVALID-AMOUNT-VALUE)
    (asserts! (is-valid-recipient recipient-address) ERR-INVALID-RECIPIENT)
    (try! (ft-mint? scholarly-reputation-points token-amount recipient-address))
    (ok token-amount)
  )
)

;; Core reward distribution functions
(define-public (distribute-peer-review-reward (reviewer-address principal) (reviewed-publication-id uint))
  (begin
    (asserts! (is-valid-recipient reviewer-address) ERR-INVALID-RECIPIENT)
    (let (
      (current-profile-data (get-or-initialize-contributor-profile reviewer-address))
      (updated-review-count (+ (get completed-peer-review-count current-profile-data) u1))
      (updated-reputation-total (+ (get accumulated-reputation-score current-profile-data) reward-amount-for-peer-reviews))
    )
      (try! (ft-mint? scholarly-reputation-points reward-amount-for-peer-reviews reviewer-address))
      (map-set academic-contributor-profiles reviewer-address
        (merge current-profile-data {
          completed-peer-review-count: updated-review-count,
          accumulated-reputation-score: updated-reputation-total
        })
      )
      (var-set total-academic-contributions (+ (var-get total-academic-contributions) u1))
      (ok reward-amount-for-peer-reviews)
    )
  )
)

(define-public (distribute-citation-reward (cited-author-address principal) (citing-publication-id uint))
  (begin
    (asserts! (is-valid-recipient cited-author-address) ERR-INVALID-RECIPIENT)
    (let (
      (current-profile-data (get-or-initialize-contributor-profile cited-author-address))
      (updated-citation-count (+ (get received-citation-count current-profile-data) u1))
      (updated-reputation-total (+ (get accumulated-reputation-score current-profile-data) reward-amount-for-citations))
    )
      (try! (ft-mint? scholarly-reputation-points reward-amount-for-citations cited-author-address))
      (map-set academic-contributor-profiles cited-author-address
        (merge current-profile-data {
          received-citation-count: updated-citation-count,
          accumulated-reputation-score: updated-reputation-total
        })
      )
      (var-set total-academic-contributions (+ (var-get total-academic-contributions) u1))
      (ok reward-amount-for-citations)
    )
  )
)

(define-public (distribute-feedback-reward (feedback-provider-address principal) (feedback-reference-id uint))
  (begin
    (asserts! (is-valid-recipient feedback-provider-address) ERR-INVALID-RECIPIENT)
    (let (
      (current-profile-data (get-or-initialize-contributor-profile feedback-provider-address))
      (updated-feedback-count (+ (get provided-feedback-count current-profile-data) u1))
      (updated-reputation-total (+ (get accumulated-reputation-score current-profile-data) reward-amount-for-feedback))
    )
      (try! (ft-mint? scholarly-reputation-points reward-amount-for-feedback feedback-provider-address))
      (map-set academic-contributor-profiles feedback-provider-address
        (merge current-profile-data {
          provided-feedback-count: updated-feedback-count,
          accumulated-reputation-score: updated-reputation-total
        })
      )
      (var-set total-academic-contributions (+ (var-get total-academic-contributions) u1))
      (ok reward-amount-for-feedback)
    )
  )
)

(define-public (distribute-publication-reward (author-address principal) (published-work-id uint))
  (begin
    (asserts! (is-valid-recipient author-address) ERR-INVALID-RECIPIENT)
    (let (
      (current-profile-data (get-or-initialize-contributor-profile author-address))
      (updated-publication-count (+ (get published-work-count current-profile-data) u1))
      (updated-reputation-total (+ (get accumulated-reputation-score current-profile-data) reward-amount-for-publications))
    )
      (try! (ft-mint? scholarly-reputation-points reward-amount-for-publications author-address))
      (map-set academic-contributor-profiles author-address
        (merge current-profile-data {
          published-work-count: updated-publication-count,
          accumulated-reputation-score: updated-reputation-total
        })
      )
      (var-set total-academic-contributions (+ (var-get total-academic-contributions) u1))
      (ok reward-amount-for-publications)
    )
  )
)

(define-public (distribute-collaboration-reward (collaborator-address principal) (collaborative-project-id uint))
  (begin
    (asserts! (is-valid-recipient collaborator-address) ERR-INVALID-RECIPIENT)
    (let (
      (current-profile-data (get-or-initialize-contributor-profile collaborator-address))
      (updated-collaboration-count (+ (get collaboration-participation-count current-profile-data) u1))
      (updated-reputation-total (+ (get accumulated-reputation-score current-profile-data) reward-amount-for-collaborations))
    )
      (try! (ft-mint? scholarly-reputation-points reward-amount-for-collaborations collaborator-address))
      (map-set academic-contributor-profiles collaborator-address
        (merge current-profile-data {
          collaboration-participation-count: updated-collaboration-count,
          accumulated-reputation-score: updated-reputation-total
        })
      )
      (var-set total-academic-contributions (+ (var-get total-academic-contributions) u1))
      (ok reward-amount-for-collaborations)
    )
  )
)

;; Staking mechanism functions
(define-public (deposit-stake-for-moderation (stake-amount uint))
  (begin
    (asserts! (>= stake-amount minimum-stake-required-for-reviews) ERR-INSUFFICIENT-STAKE-AMOUNT)
    (asserts! (>= (ft-get-balance scholarly-reputation-points tx-sender) stake-amount) ERR-INSUFFICIENT-TOKEN-BALANCE)
    (try! (ft-transfer? scholarly-reputation-points stake-amount tx-sender (as-contract tx-sender)))
    (map-set contributor-staked-balances tx-sender 
      (+ (default-to u0 (map-get? contributor-staked-balances tx-sender)) stake-amount)
    )
    (ok stake-amount)
  )
)

(define-public (withdraw-staked-tokens (withdrawal-amount uint))
  (let (
    (current-stake-balance (default-to u0 (map-get? contributor-staked-balances tx-sender)))
  )
    (asserts! (>= current-stake-balance withdrawal-amount) ERR-INSUFFICIENT-TOKEN-BALANCE)
    (try! (as-contract (ft-transfer? scholarly-reputation-points withdrawal-amount tx-sender tx-sender)))
    (map-set contributor-staked-balances tx-sender (- current-stake-balance withdrawal-amount))
    (ok withdrawal-amount)
  )
)

;; Review submission and validation functions
(define-public (submit-staked-publication-review 
  (target-publication-id uint) 
  (assigned-quality-rating uint) 
  (detailed-review-text (string-ascii 500))
  (committed-stake-amount uint)
)
  (begin
    (asserts! (is-valid-review-text detailed-review-text) ERR-INVALID-REVIEW-TEXT)
    (asserts! (and (>= assigned-quality-rating minimum-rating-value) 
                   (<= assigned-quality-rating maximum-rating-value)) ERR-INVALID-RATING-VALUE)
    (let (
      (new-review-identifier (+ (var-get global-review-identifier-counter) u1))
      (reviewer-current-stake (default-to u0 (map-get? contributor-staked-balances tx-sender)))
    )
      (asserts! (>= reviewer-current-stake committed-stake-amount) ERR-INSUFFICIENT-STAKE-AMOUNT)
      (asserts! (>= committed-stake-amount minimum-stake-required-for-reviews) ERR-INSUFFICIENT-STAKE-AMOUNT)
      (asserts! (is-none (map-get? scholarly-publication-reviews target-publication-id)) ERR-DUPLICATE-REVIEW-SUBMISSION)
      (map-set scholarly-publication-reviews new-review-identifier {
        reviewing-scholar: tx-sender,
        quality-rating: assigned-quality-rating,
        staked-token-amount: committed-stake-amount,
        review-commentary: detailed-review-text,
        submission-block-height: stacks-block-height,
        community-validated: false
      })
      (var-set global-review-identifier-counter new-review-identifier)
      (ok new-review-identifier)
    )
  )
)

(define-public (validate-submitted-review (review-identifier uint) (validation-approval bool))
  (let (
    (review-record (unwrap! (map-get? scholarly-publication-reviews review-identifier) ERR-REVIEW-RECORD-NOT-FOUND))
    (validator-stake-balance (default-to u0 (map-get? contributor-staked-balances tx-sender)))
    (current-validation-data (default-to 
      { participating-validators: (list), total-validation-count: u0, reached-consensus: false }
      (map-get? review-consensus-tracking review-identifier)
    ))
  )
    (asserts! (>= validator-stake-balance minimum-stake-required-for-reviews) ERR-INSUFFICIENT-STAKE-AMOUNT)
    (asserts! (not (get reached-consensus current-validation-data)) ERR-UNAUTHORIZED-ACCESS)
    (let (
      (updated-validator-list (unwrap! (as-max-len? 
        (append (get participating-validators current-validation-data) tx-sender) 
        u10) ERR-UNAUTHORIZED-ACCESS))
      (incremented-validation-count (+ (get total-validation-count current-validation-data) u1))
    )
      (map-set review-consensus-tracking review-identifier {
        participating-validators: updated-validator-list,
        total-validation-count: incremented-validation-count,
        reached-consensus: (>= incremented-validation-count minimum-validators-for-consensus)
      })
      (if (and (>= incremented-validation-count minimum-validators-for-consensus) validation-approval)
        (begin
          (try! (distribute-peer-review-reward (get reviewing-scholar review-record) review-identifier))
          (ok u1)
        )
        (ok u1)
      )
    )
  )
)

;; Read-only query functions
(define-read-only (get-scholar-reputation-balance (scholar-address principal))
  (ft-get-balance scholarly-reputation-points scholar-address)
)

(define-read-only (get-scholar-contribution-profile (scholar-address principal))
  (get-or-initialize-contributor-profile scholar-address)
)

(define-read-only (get-scholar-staked-amount (scholar-address principal))
  (default-to u0 (map-get? contributor-staked-balances scholar-address))
)

(define-read-only (get-publication-review-details (review-identifier uint))
  (map-get? scholarly-publication-reviews review-identifier)
)

(define-read-only (get-review-validation-status (review-identifier uint))
  (map-get? review-consensus-tracking review-identifier)
)

(define-read-only (get-protocol-statistics)
  {
    total-contributions: (var-get total-academic-contributions),
    total-reviews: (var-get global-review-identifier-counter),
    total-supply: (ft-get-supply scholarly-reputation-points)
  }
)

(define-read-only (calculate-weighted-reputation-score (scholar-address principal))
  (let (
    (profile-data (get-or-initialize-contributor-profile scholar-address))
  )
    (+
      (* (get completed-peer-review-count profile-data) reward-amount-for-peer-reviews)
      (* (get received-citation-count profile-data) reward-amount-for-citations)
      (* (get provided-feedback-count profile-data) reward-amount-for-feedback)
      (* (get published-work-count profile-data) reward-amount-for-publications)
      (* (get collaboration-participation-count profile-data) reward-amount-for-collaborations)
    )
  )
)

(define-read-only (get-total-contribution-count (scholar-address principal))
  (let (
    (profile-data (get-or-initialize-contributor-profile scholar-address))
  )
    (+
      (get completed-peer-review-count profile-data)
      (get received-citation-count profile-data)
      (get provided-feedback-count profile-data)
      (get published-work-count profile-data)
      (get collaboration-participation-count profile-data)
    )
  )
)