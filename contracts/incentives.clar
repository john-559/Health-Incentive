;; Decentralized Health Incentive Protocol

(define-trait health-badge-trait
  (
    (transfer (uint principal principal) (response bool uint))
    (get-owner (uint) (response (optional principal) uint))
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
  )
)

(define-constant ERR-NO-PERMISSION (err u600))
(define-constant ERR-DEPOSIT-SMALL (err u601))
(define-constant ERR-ACTION-DENIED (err u602))
(define-constant ERR-INCENTIVE-USED (err u603))
(define-constant ERR-INVALID-USER (err u604))
(define-constant ERR-FROZEN (err u605))
(define-constant ERR-OPERATION-FAILED (err u606))
(define-constant ERR-CREDITS-INSUFFICIENT (err u607))
(define-constant ERR-BADGE-ERROR (err u608))
(define-constant ERR-MEMBER-ABSENT (err u609))
(define-constant ERR-AMOUNT-NULL (err u610))

(define-constant protocol-manager tx-sender)
(define-constant badge-uri "https://wellnesspool.health/badge")
(define-constant elite-member-factor u18)
(define-constant wellness-boost u11)
(define-constant week-blocks u1008)

(define-data-var min-deposit uint u1200000)
(define-data-var pool-total uint u0)
(define-data-var member-count uint u0)
(define-data-var protocol-frozen bool false)
(define-data-var activity-tracker uint u0)

(define-map member-health-stats 
    principal 
    {
        total-deposits: uint,
        activities-logged: uint,
        last-activity-block: uint,
        elite-incentive-claimed: bool,
        weekly-consistency: uint
    }
)

(define-map activity-journal 
    uint 
    {
        member: principal,
        deposit-value: uint,
        logged-at: uint,
        badge-id: uint,
        activity-category: (optional (string-ascii 64))
    }
)

(define-fungible-token wellness-credits)

(define-private (validate-manager)
    (is-eq tx-sender protocol-manager)
)

(define-private (retrieve-member-stats (user principal))
    (default-to 
        {
            total-deposits: u0,
            activities-logged: u0,
            last-activity-block: u0,
            elite-incentive-claimed: false,
            weekly-consistency: u0
        }
        (map-get? member-health-stats user)
    )
)

(define-private (update-member-metrics (user principal) (deposit uint))
    (let (
        (current (retrieve-member-stats user))
        (new-activities (+ (get activities-logged current) u1))
        (new-total (+ (get total-deposits current) deposit))
        (consistency (get weekly-consistency current))
        (last-block (get last-activity-block current))
        (new-consistency (if (< (- block-height last-block) week-blocks)
            (+ consistency u1)
            u1))
    )
    (map-set member-health-stats 
        user
        {
            total-deposits: new-total,
            activities-logged: new-activities,
            last-activity-block: block-height,
            elite-incentive-claimed: (get elite-incentive-claimed current),
            weekly-consistency: new-consistency
        }
    ))
)

(define-public (log-health-activity (deposit uint) (category (optional (string-ascii 64))))
    (begin
        (asserts! (not (var-get protocol-frozen)) ERR-FROZEN)
        (asserts! (> deposit u0) ERR-AMOUNT-NULL)
        (asserts! (>= deposit (var-get min-deposit)) ERR-DEPOSIT-SMALL)
        
        (try! (stx-transfer? deposit tx-sender (as-contract tx-sender)))
        
        (var-set pool-total (+ (var-get pool-total) deposit))
        (update-member-metrics tx-sender deposit)
        
        (try! (ft-mint? wellness-credits deposit tx-sender))
        
        (map-set activity-journal 
            (var-get activity-tracker)
            {
                member: tx-sender,
                deposit-value: deposit,
                logged-at: block-height,
                badge-id: (var-get activity-tracker),
                activity-category: category
            }
        )
        
        (var-set activity-tracker (+ (var-get activity-tracker) u1))
        
        (if (is-eq (get activities-logged (retrieve-member-stats tx-sender)) u1)
            (var-set member-count (+ (var-get member-count) u1))
            true
        )
        
        (ok true)
    )
)

(define-public (claim-elite-incentive)
    (let (
        (stats (retrieve-member-stats tx-sender))
    )
    (begin
        (asserts! (not (var-get protocol-frozen)) ERR-FROZEN)
        (asserts! (>= (get total-deposits stats) 
            (* (var-get min-deposit) elite-member-factor)) 
            ERR-CREDITS-INSUFFICIENT)
        (asserts! (not (get elite-incentive-claimed stats)) ERR-INCENTIVE-USED)
        
        (map-set member-health-stats 
            tx-sender
            (merge stats { elite-incentive-claimed: true })
        )
        
        (try! (ft-mint? wellness-credits 
            (/ (get total-deposits stats) wellness-boost) 
            tx-sender))
        
        (ok true)
    ))
)

(define-public (configure-min-deposit (new-min uint))
    (begin
        (asserts! (validate-manager) ERR-NO-PERMISSION)
        (asserts! (> new-min u0) ERR-AMOUNT-NULL)
        (var-set min-deposit new-min)
        (ok true)
    )
)

(define-public (toggle-protocol-freeze)
    (begin
        (asserts! (validate-manager) ERR-NO-PERMISSION)
        (var-set protocol-frozen (not (var-get protocol-frozen)))
        (ok true)
    )
)

(define-public (withdraw-pool-funds (amount uint))
    (begin
        (asserts! (validate-manager) ERR-NO-PERMISSION)
        (asserts! (> amount u0) ERR-AMOUNT-NULL)
        (try! (as-contract (stx-transfer? amount tx-sender protocol-manager)))
        (ok true)
    )
)

(define-read-only (get-member-profile (user principal))
    (match (map-get? member-health-stats user)
        profile (ok profile)
        ERR-MEMBER-ABSENT
    )
)

(define-read-only (get-activity-details (id uint))
    (match (map-get? activity-journal id)
        details (ok details)
        ERR-MEMBER-ABSENT
    )
)

(define-read-only (pool-metrics)
    (ok {
        total-pool: (var-get pool-total),
        members: (var-get member-count),
        min-required: (var-get min-deposit),
        frozen-status: (var-get protocol-frozen),
        activity-count: (var-get activity-tracker)
    })
)