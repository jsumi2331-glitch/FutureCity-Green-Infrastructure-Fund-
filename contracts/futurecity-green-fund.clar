(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-project-not-found (err u104))
(define-constant err-proposal-not-found (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-unauthorized (err u107))
(define-constant err-already-voted (err u108))
(define-constant err-voting-closed (err u109))
(define-constant err-already-funded (err u110))
(define-constant err-project-not-active (err u111))
(define-constant err-invalid-impact (err u112))

(define-data-var next-stakeholder-id uint u1)
(define-data-var next-project-id uint u1)
(define-data-var next-proposal-id uint u1)
(define-data-var next-report-id uint u1)
(define-data-var fund-treasury uint u0)
(define-data-var total-stakeholders uint u0)
(define-data-var registration-fee uint u20000)
(define-data-var min-proposal-amount uint u500000)
(define-data-var voting-duration uint u1440)

(define-map fund-stakeholders principal {
    id: uint,
    name: (string-ascii 256),
    stakeholder-type: (string-ascii 32),
    location: (string-ascii 128),
    expertise-area: (string-ascii 128),
    reputation: uint,
    join-block: uint,
    active: bool,
    contributions-made: uint,
    projects-supported: uint,
    environmental-impact-score: uint
})

(define-map green-projects uint {
    id: uint,
    title: (string-ascii 256),
    description: (string-ascii 512),
    project-type: (string-ascii 64),
    location: (string-ascii 128),
    developer: principal,
    estimated-cost: uint,
    current-funding: uint,
    target-funding: uint,
    environmental-category: (string-ascii 64),
    expected-impact: uint,
    actual-impact: uint,
    status: (string-ascii 32),
    created-block: uint,
    completion-deadline: uint,
    completed: bool,
    verified: bool
})

(define-map funding-proposals uint {
    id: uint,
    project-id: uint,
    title: (string-ascii 256),
    description: (string-ascii 512),
    amount-requested: uint,
    proposer: principal,
    created-block: uint,
    voting-end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    total-voters: uint,
    executed: bool,
    approved: bool,
    environmental-urgency: uint
})

(define-map stakeholder-votes {stakeholder: principal, proposal-id: uint} bool)

(define-map impact-reports uint {
    id: uint,
    project-id: uint,
    reporter: principal,
    report-type: (string-ascii 64),
    environmental-metrics: (string-ascii 512),
    carbon-reduction: uint,
    energy-efficiency: uint,
    biodiversity-score: uint,
    community-benefit: uint,
    verified: bool,
    verification-block: uint,
    report-block: uint
})

(define-map project-investments {investor: principal, project-id: uint} {
    amount-invested: uint,
    investment-block: uint,
    returns-expected: uint,
    impact-commitment: uint
})

(define-map green-certifications uint {
    project-id: uint,
    certification-type: (string-ascii 128),
    issuer: principal,
    certification-level: uint,
    validity-blocks: uint,
    issued-block: uint,
    verified: bool
})

(define-data-var next-certification-id uint u1)

(define-public (register-stakeholder 
    (name (string-ascii 256))
    (stakeholder-type (string-ascii 32))
    (location (string-ascii 128))
    (expertise-area (string-ascii 128))
)
    (let ((stakeholder-id (var-get next-stakeholder-id)))
        (asserts! (is-none (map-get? fund-stakeholders tx-sender)) err-already-registered)
        (try! (stx-transfer? (var-get registration-fee) tx-sender (as-contract tx-sender)))
        (map-set fund-stakeholders tx-sender {
            id: stakeholder-id,
            name: name,
            stakeholder-type: stakeholder-type,
            location: location,
            expertise-area: expertise-area,
            reputation: u100,
            join-block: stacks-block-height,
            active: true,
            contributions-made: u0,
            projects-supported: u0,
            environmental-impact-score: u0
        })
        (var-set next-stakeholder-id (+ stakeholder-id u1))
        (var-set total-stakeholders (+ (var-get total-stakeholders) u1))
        (var-set fund-treasury (+ (var-get fund-treasury) (var-get registration-fee)))
        (ok stakeholder-id)
    )
)

(define-public (create-green-project 
    (title (string-ascii 256))
    (description (string-ascii 512))
    (project-type (string-ascii 64))
    (location (string-ascii 128))
    (estimated-cost uint)
    (target-funding uint)
    (environmental-category (string-ascii 64))
    (expected-impact uint)
    (completion-deadline-blocks uint)
)
    (let ((project-id (var-get next-project-id)))
        (asserts! (is-some (map-get? fund-stakeholders tx-sender)) err-not-registered)
        (asserts! (> estimated-cost u0) err-invalid-amount)
        (asserts! (> target-funding u0) err-invalid-amount)
        (asserts! (<= expected-impact u100) err-invalid-impact)
        (map-set green-projects project-id {
            id: project-id,
            title: title,
            description: description,
            project-type: project-type,
            location: location,
            developer: tx-sender,
            estimated-cost: estimated-cost,
            current-funding: u0,
            target-funding: target-funding,
            environmental-category: environmental-category,
            expected-impact: expected-impact,
            actual-impact: u0,
            status: "planning",
            created-block: stacks-block-height,
            completion-deadline: (+ stacks-block-height completion-deadline-blocks),
            completed: false,
            verified: false
        })
        (var-set next-project-id (+ project-id u1))
        (ok project-id)
    )
)

(define-public (contribute-to-fund (amount uint))
    (begin
        (asserts! (is-some (map-get? fund-stakeholders tx-sender)) err-not-registered)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set fund-treasury (+ (var-get fund-treasury) amount))
        (let ((stakeholder (unwrap! (map-get? fund-stakeholders tx-sender) err-not-registered)))
            (map-set fund-stakeholders tx-sender (merge stakeholder {
                contributions-made: (+ (get contributions-made stakeholder) amount),
                reputation: (+ (get reputation stakeholder) (/ amount u1000))
            }))
        )
        (ok amount)
    )
)

(define-public (create-funding-proposal 
    (project-id uint)
    (title (string-ascii 256))
    (description (string-ascii 512))
    (amount-requested uint)
    (environmental-urgency uint)
)
    (let ((proposal-id (var-get next-proposal-id))
          (project (unwrap! (map-get? green-projects project-id) err-project-not-found)))
        (asserts! (is-some (map-get? fund-stakeholders tx-sender)) err-not-registered)
        (asserts! (>= amount-requested (var-get min-proposal-amount)) err-invalid-amount)
        (asserts! (<= environmental-urgency u10) err-invalid-impact)
        (map-set funding-proposals proposal-id {
            id: proposal-id,
            project-id: project-id,
            title: title,
            description: description,
            amount-requested: amount-requested,
            proposer: tx-sender,
            created-block: stacks-block-height,
            voting-end-block: (+ stacks-block-height (var-get voting-duration)),
            yes-votes: u0,
            no-votes: u0,
            total-voters: u0,
            executed: false,
            approved: false,
            environmental-urgency: environmental-urgency
        })
        (var-set next-proposal-id (+ proposal-id u1))
        (ok proposal-id)
    )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let ((proposal (unwrap! (map-get? funding-proposals proposal-id) err-proposal-not-found))
          (stakeholder (unwrap! (map-get? fund-stakeholders tx-sender) err-not-registered)))
        (asserts! (< stacks-block-height (get voting-end-block proposal)) err-voting-closed)
        (asserts! (is-none (map-get? stakeholder-votes {stakeholder: tx-sender, proposal-id: proposal-id})) err-already-voted)
        (map-set stakeholder-votes {stakeholder: tx-sender, proposal-id: proposal-id} vote-for)
        (if vote-for
            (map-set funding-proposals proposal-id (merge proposal {
                yes-votes: (+ (get yes-votes proposal) u1),
                total-voters: (+ (get total-voters proposal) u1)
            }))
            (map-set funding-proposals proposal-id (merge proposal {
                no-votes: (+ (get no-votes proposal) u1),
                total-voters: (+ (get total-voters proposal) u1)
            }))
        )
        (ok vote-for)
    )
)

(define-public (execute-funding-proposal (proposal-id uint))
    (let ((proposal (unwrap! (map-get? funding-proposals proposal-id) err-proposal-not-found))
          (project-id (get project-id proposal))
          (project (unwrap! (map-get? green-projects project-id) err-project-not-found)))
        (asserts! (>= stacks-block-height (get voting-end-block proposal)) err-voting-closed)
        (asserts! (not (get executed proposal)) err-already-funded)
        (asserts! (>= (var-get fund-treasury) (get amount-requested proposal)) err-insufficient-funds)
        (let ((approved (> (get yes-votes proposal) (get no-votes proposal))))
            (map-set funding-proposals proposal-id (merge proposal {
                executed: true,
                approved: approved
            }))
            (if approved
                (begin
                    (map-set green-projects project-id (merge project {
                        current-funding: (+ (get current-funding project) (get amount-requested proposal)),
                        status: "funded"
                    }))
                    (var-set fund-treasury (- (var-get fund-treasury) (get amount-requested proposal)))
                    (try! (as-contract (stx-transfer? (get amount-requested proposal) tx-sender (get developer project))))
                    (let ((proposer (unwrap! (map-get? fund-stakeholders (get proposer proposal)) err-not-registered)))
                        (map-set fund-stakeholders (get proposer proposal) (merge proposer {
                            projects-supported: (+ (get projects-supported proposer) u1),
                            reputation: (+ (get reputation proposer) u20)
                        }))
                    )
                    (ok true)
                )
                (ok false)
            )
        )
    )
)

(define-public (invest-in-project (project-id uint) (amount uint) (expected-returns uint))
    (let ((project (unwrap! (map-get? green-projects project-id) err-project-not-found))
          (stakeholder (unwrap! (map-get? fund-stakeholders tx-sender) err-not-registered)))
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (is-eq (get status project) "funded") err-project-not-active)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (map-set project-investments {investor: tx-sender, project-id: project-id} {
            amount-invested: amount,
            investment-block: stacks-block-height,
            returns-expected: expected-returns,
            impact-commitment: (get expected-impact project)
        })
        (map-set green-projects project-id (merge project {
            current-funding: (+ (get current-funding project) amount)
        }))
        (map-set fund-stakeholders tx-sender (merge stakeholder {
            contributions-made: (+ (get contributions-made stakeholder) amount),
            reputation: (+ (get reputation stakeholder) (/ amount u2000))
        }))
        (ok amount)
    )
)

(define-public (submit-impact-report 
    (project-id uint)
    (report-type (string-ascii 64))
    (environmental-metrics (string-ascii 512))
    (carbon-reduction uint)
    (energy-efficiency uint)
    (biodiversity-score uint)
    (community-benefit uint)
)
    (let ((report-id (var-get next-report-id))
          (project (unwrap! (map-get? green-projects project-id) err-project-not-found)))
        (asserts! (is-some (map-get? fund-stakeholders tx-sender)) err-not-registered)
        (asserts! (<= carbon-reduction u100) err-invalid-impact)
        (asserts! (<= energy-efficiency u100) err-invalid-impact)
        (asserts! (<= biodiversity-score u100) err-invalid-impact)
        (asserts! (<= community-benefit u100) err-invalid-impact)
        (map-set impact-reports report-id {
            id: report-id,
            project-id: project-id,
            reporter: tx-sender,
            report-type: report-type,
            environmental-metrics: environmental-metrics,
            carbon-reduction: carbon-reduction,
            energy-efficiency: energy-efficiency,
            biodiversity-score: biodiversity-score,
            community-benefit: community-benefit,
            verified: false,
            verification-block: u0,
            report-block: stacks-block-height
        })
        (var-set next-report-id (+ report-id u1))
        (ok report-id)
    )
)

(define-public (verify-impact-report (report-id uint))
    (let ((report (unwrap! (map-get? impact-reports report-id) err-proposal-not-found))
          (project (unwrap! (map-get? green-projects (get project-id report)) err-project-not-found)))
        (asserts! (is-some (map-get? fund-stakeholders tx-sender)) err-not-registered)
        (map-set impact-reports report-id (merge report {
            verified: true,
            verification-block: stacks-block-height
        }))
        (let ((total-impact (/ (+ (+ (get carbon-reduction report) (get energy-efficiency report)) 
                                 (+ (get biodiversity-score report) (get community-benefit report))) u4)))
            (map-set green-projects (get project-id report) (merge project {
                actual-impact: total-impact,
                verified: true
            }))
            (let ((stakeholder (unwrap! (map-get? fund-stakeholders tx-sender) err-not-registered)))
                (map-set fund-stakeholders tx-sender (merge stakeholder {
                    environmental-impact-score: (+ (get environmental-impact-score stakeholder) total-impact),
                    reputation: (+ (get reputation stakeholder) u15)
                }))
            )
        )
        (ok true)
    )
)

(define-public (complete-project (project-id uint))
    (let ((project (unwrap! (map-get? green-projects project-id) err-project-not-found)))
        (asserts! (is-eq tx-sender (get developer project)) err-unauthorized)
        (asserts! (not (get completed project)) err-already-funded)
        (map-set green-projects project-id (merge project {
            completed: true,
            status: "completed"
        }))
        (let ((developer (unwrap! (map-get? fund-stakeholders tx-sender) err-not-registered)))
            (map-set fund-stakeholders tx-sender (merge developer {
                projects-supported: (+ (get projects-supported developer) u1),
                reputation: (+ (get reputation developer) u30),
                environmental-impact-score: (+ (get environmental-impact-score developer) (get actual-impact project))
            }))
        )
        (ok project-id)
    )
)

(define-public (issue-green-certification 
    (project-id uint)
    (certification-type (string-ascii 128))
    (certification-level uint)
    (validity-blocks uint)
)
    (let ((certification-id (var-get next-certification-id))
          (project (unwrap! (map-get? green-projects project-id) err-project-not-found)))
        (asserts! (is-some (map-get? fund-stakeholders tx-sender)) err-not-registered)
        (asserts! (<= certification-level u10) err-invalid-impact)
        (map-set green-certifications certification-id {
            project-id: project-id,
            certification-type: certification-type,
            issuer: tx-sender,
            certification-level: certification-level,
            validity-blocks: validity-blocks,
            issued-block: stacks-block-height,
            verified: false
        })
        (var-set next-certification-id (+ certification-id u1))
        (ok certification-id)
    )
)

(define-public (deactivate-stakeholder (stakeholder-principal principal))
    (let ((stakeholder (unwrap! (map-get? fund-stakeholders stakeholder-principal) err-not-registered)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set fund-stakeholders stakeholder-principal (merge stakeholder {active: false}))
        (ok true)
    )
)

(define-read-only (get-stakeholder (stakeholder-principal principal))
    (map-get? fund-stakeholders stakeholder-principal)
)

(define-read-only (get-green-project (project-id uint))
    (map-get? green-projects project-id)
)

(define-read-only (get-funding-proposal (proposal-id uint))
    (map-get? funding-proposals proposal-id)
)

(define-read-only (get-impact-report (report-id uint))
    (map-get? impact-reports report-id)
)

(define-read-only (get-project-investment (investor principal) (project-id uint))
    (map-get? project-investments {investor: investor, project-id: project-id})
)

(define-read-only (get-green-certification (certification-id uint))
    (map-get? green-certifications certification-id)
)

(define-read-only (get-stakeholder-vote (stakeholder-principal principal) (proposal-id uint))
    (map-get? stakeholder-votes {stakeholder: stakeholder-principal, proposal-id: proposal-id})
)

(define-read-only (get-fund-stats)
    (ok {
        fund-treasury: (var-get fund-treasury),
        total-stakeholders: (var-get total-stakeholders),
        registration-fee: (var-get registration-fee),
        min-proposal-amount: (var-get min-proposal-amount),
        voting-duration: (var-get voting-duration),
        total-projects: (- (var-get next-project-id) u1),
        total-proposals: (- (var-get next-proposal-id) u1),
        total-reports: (- (var-get next-report-id) u1),
        total-certifications: (- (var-get next-certification-id) u1)
    })
)

(define-read-only (calculate-environmental-impact (project-id uint))
    (match (map-get? green-projects project-id)
        project (ok (get actual-impact project))
        err-project-not-found
    )
)

(define-read-only (get-project-funding-status (project-id uint))
    (match (map-get? green-projects project-id)
        project (ok {
            current-funding: (get current-funding project),
            target-funding: (get target-funding project),
            funding-percentage: (/ (* (get current-funding project) u100) (get target-funding project))
        })
        err-project-not-found
    )
)