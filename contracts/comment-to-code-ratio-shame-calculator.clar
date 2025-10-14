;; Title: Comment-to-Code Ratio Shame Calculator
;; Version: 1.0.0
;; Summary: Measures the inverse relationship between code complexity and comment helpfulness
;; Description: A smart contract that analyzes code documentation patterns and calculates shame coefficients
;;              based on the quality and quantity of comments relative to code complexity.

;; Error constants
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-CALCULATION-ERROR (err u500))

;; Mathematical constants for shame calculation
(define-constant MIN-SHAME-COEFFICIENT u0)
(define-constant MAX-SHAME-COEFFICIENT u1000) ;; Represents 10.00 (scaled by 100)
(define-constant BASE-MULTIPLIER u100)
(define-constant COMPLEXITY-WEIGHT u150)
(define-constant TIME-DECAY-FACTOR u95) ;; 0.95 scaled by 100
(define-constant EXPERIENCE-BONUS u80) ;; 0.8 scaled by 100

;; Comment quality thresholds
(define-constant EXCELLENT-COMMENT-THRESHOLD u80)
(define-constant GOOD-COMMENT-THRESHOLD u60)
(define-constant POOR-COMMENT-THRESHOLD u30)

;; Contract owner for administrative functions
(define-data-var contract-owner principal tx-sender)
(define-data-var total-projects-analyzed uint u0)
(define-data-var global-shame-average uint u0)

;; Map to store project analysis results
(define-map project-analysis
    { project-id: (string-ascii 64) }
    {
        owner: principal,
        total-lines: uint,
        comment-lines: uint,
        helpful-comments: uint,
        code-complexity: uint,
        shame-coefficient: uint,
        analysis-timestamp: uint,
        last-updated: uint
    }
)

;; Map to track developer statistics
(define-map developer-stats
    { developer: principal }
    {
        total-projects: uint,
        average-shame: uint,
        best-shame: uint,
        worst-shame: uint,
        experience-level: uint,
        improvement-trend: int
    }
)

;; Map to store comment quality patterns
(define-map comment-patterns
    { pattern-type: (string-ascii 32) }
    {
        occurrences: uint,
        average-quality: uint,
        shame-impact: uint,
        examples: (list 5 (string-ascii 100))
    }
)

;; Map to track time-based decay analysis
(define-map temporal-analysis
    { project-id: (string-ascii 64), week: uint }
    {
        shame-coefficient: uint,
        documentation-trend: int,
        velocity-pressure: uint,
        refactor-urgency: uint
    }
)

;; Public function to analyze comment-to-code ratio and calculate shame coefficient
(define-public (analyze-comment-ratio (project-id (string-ascii 64)) 
                                     (total-lines uint) 
                                     (comment-lines uint) 
                                     (helpful-comments uint)
                                     (code-complexity uint))
    (let (
        (existing-analysis (map-get? project-analysis { project-id: project-id }))
        (shame-coefficient (calculate-shame-coefficient total-lines comment-lines helpful-comments code-complexity))
        (current-time stacks-block-height)
    )
        ;; Validate inputs
        (asserts! (and (> total-lines u0) (>= comment-lines u0) (>= helpful-comments u0)) ERR-INVALID-INPUT)
        (asserts! (<= comment-lines total-lines) ERR-INVALID-INPUT)
        (asserts! (<= helpful-comments comment-lines) ERR-INVALID-INPUT)
        (asserts! (> code-complexity u0) ERR-INVALID-INPUT)
        
        ;; Check if this is an update or new analysis
        (match existing-analysis
            existing-data 
                ;; Update existing analysis
                (begin
                    (asserts! (is-eq (get owner existing-data) tx-sender) ERR-UNAUTHORIZED)
                    (map-set project-analysis 
                        { project-id: project-id }
                        {
                            owner: tx-sender,
                            total-lines: total-lines,
                            comment-lines: comment-lines,
                            helpful-comments: helpful-comments,
                            code-complexity: code-complexity,
                            shame-coefficient: shame-coefficient,
                            analysis-timestamp: (get analysis-timestamp existing-data),
                            last-updated: current-time
                        }
                    )
                    (update-developer-statistics tx-sender shame-coefficient false)
                    (update-temporal-analysis project-id shame-coefficient)
                    (ok shame-coefficient)
                )
            ;; Create new analysis
            (begin
                (map-set project-analysis 
                    { project-id: project-id }
                    {
                        owner: tx-sender,
                        total-lines: total-lines,
                        comment-lines: comment-lines,
                        helpful-comments: helpful-comments,
                        code-complexity: code-complexity,
                        shame-coefficient: shame-coefficient,
                        analysis-timestamp: current-time,
                        last-updated: current-time
                    }
                )
                (var-set total-projects-analyzed (+ (var-get total-projects-analyzed) u1))
                (update-developer-statistics tx-sender shame-coefficient true)
                (update-temporal-analysis project-id shame-coefficient)
                (update-global-statistics shame-coefficient)
                (ok shame-coefficient)
            )
        )
    )
)

;; Public function to register a comment pattern for analysis
(define-public (register-comment-pattern (pattern-type (string-ascii 32)) 
                                        (quality-score uint)
                                        (example (string-ascii 100)))
    (let (
        (existing-pattern (map-get? comment-patterns { pattern-type: pattern-type }))
        (impact-score (calculate-pattern-impact quality-score))
    )
        (asserts! (and (> quality-score u0) (<= quality-score u100)) ERR-INVALID-INPUT)
        
        (match existing-pattern
            existing-data
                ;; Update existing pattern
                (let (
                    (new-occurrences (+ (get occurrences existing-data) u1))
                    (new-average-quality (/ (+ (* (get average-quality existing-data) (get occurrences existing-data)) quality-score) new-occurrences))
                    (updated-examples (unwrap-panic (as-max-len? (append (get examples existing-data) example) u5)))
                )
                    (map-set comment-patterns
                        { pattern-type: pattern-type }
                        {
                            occurrences: new-occurrences,
                            average-quality: new-average-quality,
                            shame-impact: impact-score,
                            examples: updated-examples
                        }
                    )
                    (ok new-average-quality)
                )
            ;; Create new pattern
            (begin
                (map-set comment-patterns
                    { pattern-type: pattern-type }
                    {
                        occurrences: u1,
                        average-quality: quality-score,
                        shame-impact: impact-score,
                        examples: (list example)
                    }
                )
                (ok quality-score)
            )
        )
    )
)

;; Read-only function to get project analysis results
(define-read-only (get-project-analysis (project-id (string-ascii 64)))
    (map-get? project-analysis { project-id: project-id })
)

;; Read-only function to get developer statistics
(define-read-only (get-developer-stats (developer principal))
    (map-get? developer-stats { developer: developer })
)

;; Read-only function to get comment pattern data
(define-read-only (get-comment-pattern (pattern-type (string-ascii 32)))
    (map-get? comment-patterns { pattern-type: pattern-type })
)

;; Read-only function to calculate shame coefficient preview
(define-read-only (preview-shame-calculation (total-lines uint) 
                                           (comment-lines uint) 
                                           (helpful-comments uint)
                                           (code-complexity uint))
    (calculate-shame-coefficient total-lines comment-lines helpful-comments code-complexity)
)

;; Read-only function to get global statistics
(define-read-only (get-global-stats)
    {
        total-projects: (var-get total-projects-analyzed),
        global-average: (var-get global-shame-average),
        contract-owner: (var-get contract-owner)
    }
)

;; Read-only function to assess project documentation health
(define-read-only (assess-documentation-health (project-id (string-ascii 64)))
    (match (map-get? project-analysis { project-id: project-id })
        analysis-data
            (let (
                (shame-level (get shame-coefficient analysis-data))
                (comment-ratio (* (/ (get comment-lines analysis-data) (get total-lines analysis-data)) u100))
                (helpfulness-ratio (* (/ (get helpful-comments analysis-data) (if (> (get comment-lines analysis-data) u1) (get comment-lines analysis-data) u1)) u100))
            )
                (some {
                    shame-level: shame-level,
                    health-status: (if (<= shame-level u200) "healthy" 
                                   (if (<= shame-level u500) "concerning" "critical")),
                    comment-ratio: comment-ratio,
                    helpfulness-ratio: helpfulness-ratio,
                    recommendations: (generate-recommendations shame-level comment-ratio helpfulness-ratio)
                })
            )
        none
    )
)

;; Private function to calculate shame coefficient using complex algorithm
(define-private (calculate-shame-coefficient (total-lines uint) 
                                           (comment-lines uint) 
                                           (helpful-comments uint)
                                           (code-complexity uint))
    (let (
        ;; Calculate basic ratios (scaled by 100 for precision)
        (comment-ratio (if (> total-lines u0) (/ (* comment-lines BASE-MULTIPLIER) total-lines) u0))
        (helpfulness-ratio (if (> comment-lines u0) (/ (* helpful-comments BASE-MULTIPLIER) comment-lines) u0))
        
        ;; Calculate complexity impact
        (complexity-impact (* code-complexity COMPLEXITY-WEIGHT))
        
        ;; Calculate base shame (higher complexity and lower comment quality = more shame)
        (base-shame (/ (* complexity-impact BASE-MULTIPLIER) (if (> (+ comment-ratio helpfulness-ratio) u1) (+ comment-ratio helpfulness-ratio) u1)))
        
        ;; Apply bounds to prevent extreme values
        (bounded-shame (if (< base-shame MIN-SHAME-COEFFICIENT) MIN-SHAME-COEFFICIENT (if (> base-shame MAX-SHAME-COEFFICIENT) MAX-SHAME-COEFFICIENT base-shame)))
    )
        bounded-shame
    )
)

;; Private function to calculate pattern impact score
(define-private (calculate-pattern-impact (quality-score uint))
    (if (>= quality-score EXCELLENT-COMMENT-THRESHOLD)
        u20
        (if (>= quality-score GOOD-COMMENT-THRESHOLD)
            u50
            (if (>= quality-score POOR-COMMENT-THRESHOLD)
                u80
                u100
            )
        )
    )
)

;; Private function to update developer statistics
(define-private (update-developer-statistics (developer principal) (new-shame uint) (is-new-project bool))
    (match (map-get? developer-stats { developer: developer })
        existing-stats
            (let (
                (total-projects (if is-new-project (+ (get total-projects existing-stats) u1) (get total-projects existing-stats)))
                (new-average (/ (+ (* (get average-shame existing-stats) (get total-projects existing-stats)) new-shame) total-projects))
                (new-best (if (< (get best-shame existing-stats) new-shame) (get best-shame existing-stats) new-shame))
                (new-worst (if (> (get worst-shame existing-stats) new-shame) (get worst-shame existing-stats) new-shame))
                (trend-change (- (to-int new-shame) (to-int (get average-shame existing-stats))))
            )
                (map-set developer-stats
                    { developer: developer }
                    {
                        total-projects: total-projects,
                        average-shame: new-average,
                        best-shame: new-best,
                        worst-shame: new-worst,
                        experience-level: (calculate-experience-level total-projects new-average),
                        improvement-trend: trend-change
                    }
                )
                true
            )
        ;; Create new developer stats
        (begin
            (map-set developer-stats
                { developer: developer }
                {
                    total-projects: u1,
                    average-shame: new-shame,
                    best-shame: new-shame,
                    worst-shame: new-shame,
                    experience-level: u1,
                    improvement-trend: 0
                }
            )
            true
        )
    )
)

;; Private function to update temporal analysis
(define-private (update-temporal-analysis (project-id (string-ascii 64)) (shame-coefficient uint))
    (let (
        (current-week (/ stacks-block-height u144)) ;; Approximate week calculation (assuming 10 min blocks)
        (velocity-pressure (calculate-velocity-pressure shame-coefficient))
    )
        (map-set temporal-analysis
            { project-id: project-id, week: current-week }
            {
                shame-coefficient: shame-coefficient,
                documentation-trend: (calculate-documentation-trend project-id shame-coefficient),
                velocity-pressure: velocity-pressure,
                refactor-urgency: (calculate-refactor-urgency shame-coefficient velocity-pressure)
            }
        )
        true
    )
)

;; Private function to update global statistics
(define-private (update-global-statistics (new-shame uint))
    (let (
        (current-average (var-get global-shame-average))
        (total-projects (var-get total-projects-analyzed))
        (new-global-average (if (> total-projects u0) 
                           (/ (+ (* current-average total-projects) new-shame) (+ total-projects u1))
                           new-shame))
    )
        (var-set global-shame-average new-global-average)
        true
    )
)

;; Private helper functions for complex calculations
(define-private (calculate-experience-level (project-count uint) (average-shame uint))
    (if (and (> project-count u10) (< average-shame u300))
        u5 ;; Expert
        (if (and (> project-count u5) (< average-shame u500))
            u4 ;; Advanced
            (if (> project-count u3)
                u3 ;; Intermediate
                (if (> project-count u1)
                    u2 ;; Novice
                    u1 ;; Beginner
                )
            )
        )
    )
)

(define-private (calculate-velocity-pressure (shame-coefficient uint))
    (if (> shame-coefficient u700) u100
        (if (> shame-coefficient u500) u75
            (if (> shame-coefficient u300) u50
                u25
            )
        )
    )
)

(define-private (calculate-documentation-trend (project-id (string-ascii 64)) (current-shame uint))
    (let (
        (current-week (/ stacks-block-height u144))
        (previous-week-data (map-get? temporal-analysis { project-id: project-id, week: (- current-week u1) }))
    )
        (match previous-week-data
            prev-data (- (to-int current-shame) (to-int (get shame-coefficient prev-data)))
            0
        )
    )
)

(define-private (calculate-refactor-urgency (shame-coefficient uint) (velocity-pressure uint))
    (/ (+ shame-coefficient velocity-pressure) u2)
)

(define-private (generate-recommendations (shame-level uint) (comment-ratio uint) (helpfulness-ratio uint))
    (if (> shame-level u700)
        "Critical: Immediate documentation overhaul required"
        (if (> shame-level u500)
            "High: Schedule dedicated documentation sprint"
            (if (> shame-level u300)
                "Medium: Improve comment quality and coverage"
                "Low: Maintain current documentation standards"
            )
        )
    )
)
