;; Title: Variable Naming Creativity Decay Tracker
;; Version: 1.0.0
;; Summary: Documents the evolution from descriptive variable names to creative gibberish
;; Description: A smart contract that tracks the progression of variable naming patterns,
;;              measuring creativity decay under pressure and providing insights into
;;              developer naming conventions over time.

;; Error constants
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-ANALYSIS-FAILED (err u500))

;; Naming quality constants
(define-constant EXCELLENT-NAMING u90)  ;; descriptive, meaningful names
(define-constant GOOD-NAMING u70)       ;; reasonably clear names
(define-constant AVERAGE-NAMING u50)    ;; abbreviated but understandable
(define-constant POOR-NAMING u30)       ;; cryptic or unclear names
(define-constant TERRIBLE-NAMING u10)   ;; single letters or gibberish

;; Entropy and creativity measurements
(define-constant MAX-ENTROPY-SCORE u1000)
(define-constant BASE-CREATIVITY-SCORE u500)
(define-constant DEADLINE-PRESSURE-MULTIPLIER u150)
(define-constant EXPERIENCE-MODIFIER u80)

;; Common bad naming patterns
(define-constant PATTERN-SINGLE-LETTER "single-letter")
(define-constant PATTERN-TEMP-VAR "temp-var")
(define-constant PATTERN-GIBBERISH "gibberish")
(define-constant PATTERN-NUMBER-SUFFIX "number-suffix")
(define-constant PATTERN-MISLEADING "misleading")

;; Time-based decay factors
(define-constant WEEKLY-DECAY-FACTOR u95)  ;; 5% decay per week
(define-constant DEADLINE-WEEK u604800)    ;; seconds in a week

;; Contract state variables
(define-data-var contract-owner principal tx-sender)
(define-data-var total-variables-tracked uint u0)
(define-data-var global-creativity-average uint BASE-CREATIVITY-SCORE)
(define-data-var worst-naming-score uint u1000)

;; Map to track individual variable naming instances
(define-map variable-instances
    { variable-id: (string-ascii 128) }
    {
        developer: principal,
        variable-name: (string-ascii 64),
        descriptiveness-score: uint,
        creativity-score: uint,
        context-appropriateness: uint,
        project-week: uint,
        deadline-pressure: uint,
        naming-pattern: (string-ascii 32),
        timestamp: uint
    }
)

;; Map to track developer naming evolution over time
(define-map developer-naming-history
    { developer: principal }
    {
        total-variables: uint,
        average-creativity: uint,
        best-naming-score: uint,
        worst-naming-score: uint,
        current-streak: uint,
        longest-good-streak: uint,
        decay-velocity: int,
        experience-bonus: uint
    }
)

;; Map to track naming patterns and their frequencies
(define-map naming-patterns
    { pattern-name: (string-ascii 32) }
    {
        total-occurrences: uint,
        average-quality-impact: uint,
        pressure-correlation: uint,
        examples: (list 10 (string-ascii 64)),
        severity-level: uint
    }
)

;; Map to track project-based naming decay over time
(define-map project-naming-timeline
    { project-id: (string-ascii 64), week: uint }
    {
        average-naming-quality: uint,
        creativity-decay: int,
        pressure-indicators: uint,
        refactoring-urgency: uint,
        variable-count: uint
    }
)

;; Map to store entropy analysis for variable names
(define-map entropy-analysis
    { entropy-id: (string-ascii 64) }
    {
        variable-name: (string-ascii 64),
        entropy-score: uint,
        complexity-rating: uint,
        readability-index: uint,
        maintenance-risk: uint,
        semantic-value: uint
    }
)

;; Public function to register and analyze a variable name
(define-public (register-variable-name (variable-id (string-ascii 128))
                                      (variable-name (string-ascii 64))
                                      (project-id (string-ascii 64))
                                      (project-week uint)
                                      (deadline-pressure uint))
    (let (
        (descriptiveness (calculate-descriptiveness variable-name))
        (creativity-score (calculate-creativity-score variable-name project-week deadline-pressure))
        (context-score (calculate-context-appropriateness variable-name))
        (naming-pattern (identify-naming-pattern variable-name))
        (current-time stacks-block-height)
        (existing-variable (map-get? variable-instances { variable-id: variable-id }))
    )
        ;; Validate inputs
        (asserts! (> (len variable-name) u0) ERR-INVALID-INPUT)
        (asserts! (> project-week u0) ERR-INVALID-INPUT)
        (asserts! (<= deadline-pressure u100) ERR-INVALID-INPUT)
        
        ;; Check if updating existing variable or creating new one
        (match existing-variable
            existing-data
                ;; Update existing variable analysis
                (begin
                    (asserts! (is-eq (get developer existing-data) tx-sender) ERR-UNAUTHORIZED)
                    (map-set variable-instances
                        { variable-id: variable-id }
                        {
                            developer: tx-sender,
                            variable-name: variable-name,
                            descriptiveness-score: descriptiveness,
                            creativity-score: creativity-score,
                            context-appropriateness: context-score,
                            project-week: project-week,
                            deadline-pressure: deadline-pressure,
                            naming-pattern: naming-pattern,
                            timestamp: current-time
                        }
                    )
                    (update-developer-naming-stats tx-sender creativity-score false)
                    (update-project-timeline project-id project-week creativity-score)
                    (update-pattern-statistics naming-pattern creativity-score deadline-pressure variable-name)
                    (ok creativity-score)
                )
            ;; Create new variable analysis
            (begin
                (map-set variable-instances
                    { variable-id: variable-id }
                    {
                        developer: tx-sender,
                        variable-name: variable-name,
                        descriptiveness-score: descriptiveness,
                        creativity-score: creativity-score,
                        context-appropriateness: context-score,
                        project-week: project-week,
                        deadline-pressure: deadline-pressure,
                        naming-pattern: naming-pattern,
                        timestamp: current-time
                    }
                )
                (var-set total-variables-tracked (+ (var-get total-variables-tracked) u1))
                (update-developer-naming-stats tx-sender creativity-score true)
                (update-project-timeline project-id project-week creativity-score)
                (update-pattern-statistics naming-pattern creativity-score deadline-pressure variable-name)
                (update-global-naming-stats creativity-score)
                (create-entropy-analysis variable-id variable-name)
                (ok creativity-score)
            )
        )
    )
)

;; Public function to analyze naming entropy for a specific variable
(define-public (analyze-naming-entropy (entropy-id (string-ascii 64))
                                      (variable-name (string-ascii 64)))
    (let (
        (entropy-score (calculate-entropy variable-name))
        (complexity-rating (calculate-complexity-rating variable-name))
        (readability-index (calculate-readability-index variable-name))
        (maintenance-risk (calculate-maintenance-risk variable-name entropy-score))
        (semantic-value (calculate-semantic-value variable-name))
    )
        (asserts! (> (len variable-name) u0) ERR-INVALID-INPUT)
        
        (map-set entropy-analysis
            { entropy-id: entropy-id }
            {
                variable-name: variable-name,
                entropy-score: entropy-score,
                complexity-rating: complexity-rating,
                readability-index: readability-index,
                maintenance-risk: maintenance-risk,
                semantic-value: semantic-value
            }
        )
        (ok {
            entropy: entropy-score,
            complexity: complexity-rating,
            readability: readability-index,
            risk: maintenance-risk,
            semantic: semantic-value
        })
    )
)

;; Read-only function to get variable analysis
(define-read-only (get-variable-analysis (variable-id (string-ascii 128)))
    (map-get? variable-instances { variable-id: variable-id })
)

;; Read-only function to get developer naming history
(define-read-only (get-developer-naming-history (developer principal))
    (map-get? developer-naming-history { developer: developer })
)

;; Read-only function to get naming pattern statistics
(define-read-only (get-naming-pattern-stats (pattern-name (string-ascii 32)))
    (map-get? naming-patterns { pattern-name: pattern-name })
)

;; Read-only function to get project naming timeline
(define-read-only (get-project-timeline (project-id (string-ascii 64)) (week uint))
    (map-get? project-naming-timeline { project-id: project-id, week: week })
)

;; Read-only function to get entropy analysis
(define-read-only (get-entropy-analysis (entropy-id (string-ascii 64)))
    (map-get? entropy-analysis { entropy-id: entropy-id })
)

;; Read-only function to preview naming score calculation
(define-read-only (preview-naming-score (variable-name (string-ascii 64))
                                       (project-week uint)
                                       (deadline-pressure uint))
    {
        descriptiveness: (calculate-descriptiveness variable-name),
        creativity: (calculate-creativity-score variable-name project-week deadline-pressure),
        context-appropriateness: (calculate-context-appropriateness variable-name),
        pattern: (identify-naming-pattern variable-name)
    }
)

;; Read-only function to get global naming statistics
(define-read-only (get-global-naming-stats)
    {
        total-variables: (var-get total-variables-tracked),
        average-creativity: (var-get global-creativity-average),
        worst-score: (var-get worst-naming-score),
        contract-owner: (var-get contract-owner)
    }
)

;; Read-only function to assess naming health for a project
(define-read-only (assess-project-naming-health (project-id (string-ascii 64)) (week uint))
    (match (map-get? project-naming-timeline { project-id: project-id, week: week })
        timeline-data
            (let (
                (quality-level (get average-naming-quality timeline-data))
                (decay-rate (get creativity-decay timeline-data))
                (pressure-level (get pressure-indicators timeline-data))
            )
                (some {
                    quality-level: quality-level,
                    health-status: (if (>= quality-level u70) "healthy"
                                  (if (>= quality-level u40) "concerning" "critical")),
                    decay-rate: decay-rate,
                    pressure-indicators: pressure-level,
                    recommendations: (generate-naming-recommendations quality-level decay-rate pressure-level)
                })
            )
        none
    )
)

;; Private function to calculate descriptiveness score
(define-private (calculate-descriptiveness (variable-name (string-ascii 64)))
    (let (
        (name-length (len variable-name))
        (has-vowels (> (+ (if (is-some (index-of variable-name "a")) u1 u0)
                         (if (is-some (index-of variable-name "e")) u1 u0)
                         (if (is-some (index-of variable-name "i")) u1 u0)
                         (if (is-some (index-of variable-name "o")) u1 u0)
                         (if (is-some (index-of variable-name "u")) u1 u0)) u0))
    )
        (if (< name-length u2)
            TERRIBLE-NAMING
            (if (< name-length u4)
                POOR-NAMING
                (if (and (>= name-length u8) has-vowels)
                    EXCELLENT-NAMING
                    (if (>= name-length u5)
                        GOOD-NAMING
                        AVERAGE-NAMING
                    )
                )
            )
        )
    )
)

;; Private function to calculate creativity score with decay
(define-private (calculate-creativity-score (variable-name (string-ascii 64))
                                           (project-week uint)
                                           (deadline-pressure uint))
    (let (
        (base-score (calculate-descriptiveness variable-name))
        (time-decay-factor (/ (* WEEKLY-DECAY-FACTOR project-week) u100))
        (pressure-impact (/ (* deadline-pressure DEADLINE-PRESSURE-MULTIPLIER) u100))
        (adjusted-score (- base-score (+ time-decay-factor pressure-impact)))
    )
        (if (> adjusted-score u1) adjusted-score u1)
    )
)

;; Private function to calculate context appropriateness
(define-private (calculate-context-appropriateness (variable-name (string-ascii 64)))
    (let (
        (name-length (len variable-name))
        (has-meaningful-parts (> name-length u3))
    )
        (if has-meaningful-parts
            (if (> name-length u15)
                u70  ;; might be overly verbose
                u90  ;; good balance
            )
            u30  ;; too short for context
        )
    )
)

;; Private function to identify naming patterns
(define-private (identify-naming-pattern (variable-name (string-ascii 64)))
    (let (
        (name-length (len variable-name))
        (first-char (unwrap-panic (element-at variable-name u0)))
        (has-numbers (or (is-some (index-of variable-name "1"))
                        (is-some (index-of variable-name "2"))
                        (is-some (index-of variable-name "3"))))
        (is-temp-like (or (is-eq variable-name "temp")
                         (is-eq variable-name "tmp")
                         (is-eq variable-name "t")))
    )
        (if (< name-length u2)
            PATTERN-SINGLE-LETTER
            (if is-temp-like
                PATTERN-TEMP-VAR
                (if has-numbers
                    PATTERN-NUMBER-SUFFIX
                    (if (< name-length u4)
                        PATTERN-GIBBERISH
                        "descriptive"
                    )
                )
            )
        )
    )
)

;; Private function to calculate entropy score
(define-private (calculate-entropy (variable-name (string-ascii 64)))
    (let (
        (name-length (len variable-name))
        (unique-chars (calculate-unique-characters variable-name))
        (entropy-ratio (/ (* unique-chars u100) name-length))
    )
        (if (< (* entropy-ratio u10) MAX-ENTROPY-SCORE) (* entropy-ratio u10) MAX-ENTROPY-SCORE)
    )
)

;; Private function to calculate complexity rating
(define-private (calculate-complexity-rating (variable-name (string-ascii 64)))
    (let (
        (name-length (len variable-name))
        (has-underscore (is-some (index-of variable-name "_")))
        (has-camel-case (and (> name-length u1)
                            (is-some (index-of variable-name "A"))))
    )
        (+ (* name-length u5)
           (if has-underscore u20 u0)
           (if has-camel-case u15 u0))
    )
)

;; Private function to calculate readability index
(define-private (calculate-readability-index (variable-name (string-ascii 64)))
    (let (
        (name-length (len variable-name))
        (descriptiveness (calculate-descriptiveness variable-name))
    )
        (/ (+ descriptiveness (* name-length u5)) u2)
    )
)

;; Private function to calculate maintenance risk
(define-private (calculate-maintenance-risk (variable-name (string-ascii 64)) (entropy-score uint))
    (let (
        (name-length (len variable-name))
        (risk-factor (if (< name-length u3) u80 u20))
    )
        (+ risk-factor (/ (- MAX-ENTROPY-SCORE entropy-score) u10))
    )
)

;; Private function to calculate semantic value
(define-private (calculate-semantic-value (variable-name (string-ascii 64)))
    (let (
        (descriptiveness (calculate-descriptiveness variable-name))
        (context-score (calculate-context-appropriateness variable-name))
    )
        (/ (+ descriptiveness context-score) u2)
    )
)

;; Private function to calculate unique characters (simplified approximation)
(define-private (calculate-unique-characters (variable-name (string-ascii 64)))
    (let (
        (name-length (len variable-name))
    )
        ;; Simplified calculation - assumes reasonable variety in real variable names
        (if (< name-length u3) name-length
            (if (< name-length u6) (- name-length u1)
                (if (< name-length u10) (- name-length u2)
                    (- name-length u3)
                )
            )
        )
    )
)

;; Private function to update developer naming statistics
(define-private (update-developer-naming-stats (developer principal) (new-score uint) (is-new-variable bool))
    (match (map-get? developer-naming-history { developer: developer })
        existing-history
            (let (
                (total-vars (if is-new-variable (+ (get total-variables existing-history) u1) (get total-variables existing-history)))
                (new-average (/ (+ (* (get average-creativity existing-history) (get total-variables existing-history)) new-score) total-vars))
                (new-best (if (> (get best-naming-score existing-history) new-score) (get best-naming-score existing-history) new-score))
                (new-worst (if (< (get worst-naming-score existing-history) new-score) (get worst-naming-score existing-history) new-score))
                (current-streak (if (>= new-score u70) (+ (get current-streak existing-history) u1) u0))
            )
                (map-set developer-naming-history
                    { developer: developer }
                    {
                        total-variables: total-vars,
                        average-creativity: new-average,
                        best-naming-score: new-best,
                        worst-naming-score: new-worst,
                        current-streak: current-streak,
                        longest-good-streak: (if (> current-streak (get longest-good-streak existing-history)) current-streak (get longest-good-streak existing-history)),
                        decay-velocity: (- (to-int new-score) (to-int (get average-creativity existing-history))),
                        experience-bonus: (calculate-experience-bonus total-vars new-average)
                    }
                )
                true
            )
        ;; Create new developer history
        (begin
            (map-set developer-naming-history
                { developer: developer }
                {
                    total-variables: u1,
                    average-creativity: new-score,
                    best-naming-score: new-score,
                    worst-naming-score: new-score,
                    current-streak: (if (>= new-score u70) u1 u0),
                    longest-good-streak: (if (>= new-score u70) u1 u0),
                    decay-velocity: 0,
                    experience-bonus: u1
                }
            )
            true
        )
    )
)

;; Private function to update project timeline
(define-private (update-project-timeline (project-id (string-ascii 64)) (week uint) (naming-score uint))
    (match (map-get? project-naming-timeline { project-id: project-id, week: week })
        existing-timeline
            (let (
                (var-count (+ (get variable-count existing-timeline) u1))
                (total-quality (* (get average-naming-quality existing-timeline) (get variable-count existing-timeline)))
                (new-average (/ (+ total-quality naming-score) var-count))
            )
                (map-set project-naming-timeline
                    { project-id: project-id, week: week }
                    {
                        average-naming-quality: new-average,
                        creativity-decay: (calculate-weekly-decay project-id week naming-score),
                        pressure-indicators: (calculate-pressure-indicators naming-score),
                        refactoring-urgency: (calculate-refactoring-urgency new-average),
                        variable-count: var-count
                    }
                )
                true
            )
        ;; Create new timeline entry
        (begin
            (map-set project-naming-timeline
                { project-id: project-id, week: week }
                {
                    average-naming-quality: naming-score,
                    creativity-decay: 0,
                    pressure-indicators: (calculate-pressure-indicators naming-score),
                    refactoring-urgency: (calculate-refactoring-urgency naming-score),
                    variable-count: u1
                }
            )
            true
        )
    )
)

;; Private function to update pattern statistics
(define-private (update-pattern-statistics (pattern-name (string-ascii 32)) 
                                          (quality-score uint)
                                          (pressure-level uint)
                                          (example-name (string-ascii 64)))
    (match (map-get? naming-patterns { pattern-name: pattern-name })
        existing-pattern
            (let (
                (new-occurrences (+ (get total-occurrences existing-pattern) u1))
                (total-quality (* (get average-quality-impact existing-pattern) (get total-occurrences existing-pattern)))
                (new-avg-quality (/ (+ total-quality quality-score) new-occurrences))
                (updated-examples (unwrap-panic (as-max-len? (append (get examples existing-pattern) example-name) u10)))
            )
                (map-set naming-patterns
                    { pattern-name: pattern-name }
                    {
                        total-occurrences: new-occurrences,
                        average-quality-impact: new-avg-quality,
                        pressure-correlation: (/ (+ (* (get pressure-correlation existing-pattern) (get total-occurrences existing-pattern)) pressure-level) new-occurrences),
                        examples: updated-examples,
                        severity-level: (calculate-pattern-severity new-avg-quality)
                    }
                )
                true
            )
        ;; Create new pattern
        (begin
            (map-set naming-patterns
                { pattern-name: pattern-name }
                {
                    total-occurrences: u1,
                    average-quality-impact: quality-score,
                    pressure-correlation: pressure-level,
                    examples: (list example-name),
                    severity-level: (calculate-pattern-severity quality-score)
                }
            )
            true
        )
    )
)

;; Private function to update global naming statistics
(define-private (update-global-naming-stats (new-score uint))
    (let (
        (current-average (var-get global-creativity-average))
        (total-vars (var-get total-variables-tracked))
        (new-global-average (/ (+ (* current-average total-vars) new-score) (+ total-vars u1)))
    )
        (var-set global-creativity-average new-global-average)
        (var-set worst-naming-score (if (< (var-get worst-naming-score) new-score) (var-get worst-naming-score) new-score))
        true
    )
)

;; Private function to create entropy analysis
(define-private (create-entropy-analysis (variable-id (string-ascii 128)) (variable-name (string-ascii 64)))
    (let (
        (entropy-id (unwrap-panic (as-max-len? variable-id u64)))
        (entropy-score (calculate-entropy variable-name))
        (complexity-rating (calculate-complexity-rating variable-name))
        (readability-index (calculate-readability-index variable-name))
        (maintenance-risk (calculate-maintenance-risk variable-name entropy-score))
        (semantic-value (calculate-semantic-value variable-name))
    )
        (map-set entropy-analysis
            { entropy-id: entropy-id }
            {
                variable-name: variable-name,
                entropy-score: entropy-score,
                complexity-rating: complexity-rating,
                readability-index: readability-index,
                maintenance-risk: maintenance-risk,
                semantic-value: semantic-value
            }
        )
        true
    )
)

;; Private helper functions for calculations
(define-private (calculate-experience-bonus (var-count uint) (avg-quality uint))
    (if (and (> var-count u20) (> avg-quality u80))
        u100
        (if (and (> var-count u10) (> avg-quality u60))
            u80
            (if (> var-count u5)
                u60
                u40
            )
        )
    )
)

(define-private (calculate-weekly-decay (project-id (string-ascii 64)) (current-week uint) (current-score uint))
    (match (map-get? project-naming-timeline { project-id: project-id, week: (- current-week u1) })
        prev-data (- (to-int current-score) (to-int (get average-naming-quality prev-data)))
        0
    )
)

(define-private (calculate-pressure-indicators (naming-score uint))
    (if (< naming-score u30) u90
        (if (< naming-score u50) u60
            (if (< naming-score u70) u30
                u10
            )
        )
    )
)

(define-private (calculate-refactoring-urgency (avg-quality uint))
    (if (< avg-quality u40) u100
        (if (< avg-quality u60) u70
            (if (< avg-quality u80) u40
                u10
            )
        )
    )
)

(define-private (calculate-pattern-severity (quality-score uint))
    (if (< quality-score u30) u100
        (if (< quality-score u50) u75
            (if (< quality-score u70) u50
                u25
            )
        )
    )
)

(define-private (generate-naming-recommendations (quality-level uint) (decay-rate int) (pressure-level uint))
    (if (< quality-level u40)
        "Critical: Implement naming standards immediately"
        (if (< quality-level u60)
            "High: Review and improve variable naming practices"
            (if (< quality-level u80)
                "Medium: Consider naming convention guidelines"
                "Low: Maintain current naming quality"
            )
        )
    )
)
