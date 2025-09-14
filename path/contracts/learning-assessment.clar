;; Blockchain-Based Personalized Learning Paths - Learning Assessment Contract
;; This contract manages learning assessments, competency tracking, and learning style identification

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_ASSESSMENT_NOT_FOUND (err u101))
(define-constant ERR_INVALID_SCORE (err u102))
(define-constant ERR_LEARNER_NOT_FOUND (err u103))

;; Data Variables
(define-data-var assessment-counter uint u0)

;; Data Maps
;; Learner profiles with basic information and learning preferences
(define-map learners
  { learner-id: principal }
  {
    name: (string-ascii 100),
    learning-style: (string-ascii 20), ;; visual, auditory, kinesthetic, reading
    registration-block: uint,
    total-assessments: uint,
    average-score: uint
  }
)

;; Assessment records with detailed competency tracking
(define-map assessments
  { assessment-id: uint }
  {
    learner: principal,
    assessment-type: (string-ascii 50), ;; formative, summative, diagnostic
    subject: (string-ascii 100),
    cognitive-score: uint, ;; 0-100
    skill-score: uint, ;; 0-100
    overall-score: uint, ;; 0-100
    competencies: (list 10 (string-ascii 50)), ;; list of competencies assessed
    timestamp: uint,
    assessor: principal
  }
)

;; Competency tracking for multi-dimensional assessment
(define-map learner-competencies
  { learner: principal, competency: (string-ascii 50) }
  {
    current-level: uint, ;; 1-5 proficiency scale
    assessments-count: uint,
    last-updated: uint,
    improvement-trend: int ;; positive/negative trend
  }
)

;; Learning style assessment results
(define-map learning-style-scores
  { learner: principal }
  {
    visual-score: uint,
    auditory-score: uint,
    kinesthetic-score: uint,
    reading-score: uint,
    dominant-style: (string-ascii 20),
    assessment-date: uint
  }
)

;; Public Functions

;; Register a new learner
(define-public (register-learner (name (string-ascii 100)))
  (let ((learner tx-sender))
    (map-set learners
      { learner-id: learner }
      {
        name: name,
        learning-style: "unknown",
        registration-block: stacks-block-height,
        total-assessments: u0,
        average-score: u0
      }
    )
    (ok learner)
  )
)

;; Submit a learning assessment
(define-public (submit-assessment 
  (learner principal)
  (assessment-type (string-ascii 50))
  (subject (string-ascii 100))
  (cognitive-score uint)
  (skill-score uint)
  (competencies (list 10 (string-ascii 50))))
  (let (
    (assessment-id (+ (var-get assessment-counter) u1))
    (overall-score (/ (+ cognitive-score skill-score) u2))
  )
    ;; Validate scores are within range
    (asserts! (and (<= cognitive-score u100) (<= skill-score u100)) ERR_INVALID_SCORE)
    
    ;; Check if learner exists
    (asserts! (is-some (map-get? learners { learner-id: learner })) ERR_LEARNER_NOT_FOUND)
    
    ;; Store assessment
    (map-set assessments
      { assessment-id: assessment-id }
      {
        learner: learner,
        assessment-type: assessment-type,
        subject: subject,
        cognitive-score: cognitive-score,
        skill-score: skill-score,
        overall-score: overall-score,
        competencies: competencies,
        timestamp: stacks-block-height,
        assessor: tx-sender
      }
    )
    
    ;; Update learner statistics
    (update-learner-stats learner overall-score)
    
    ;; Update competency tracking
    (update-competencies learner competencies overall-score)
    
    ;; Increment counter
    (var-set assessment-counter assessment-id)
    
    (ok assessment-id)
  )
)

;; Submit learning style assessment
(define-public (submit-learning-style-assessment
  (visual-score uint)
  (auditory-score uint)
  (kinesthetic-score uint)
  (reading-score uint))
  (let (
    (learner tx-sender)
    (dominant-style (determine-dominant-style visual-score auditory-score kinesthetic-score reading-score))
  )
    ;; Validate scores
    (asserts! (and 
      (<= visual-score u100)
      (<= auditory-score u100)
      (<= kinesthetic-score u100)
      (<= reading-score u100)) ERR_INVALID_SCORE)
    
    ;; Store learning style results
    (map-set learning-style-scores
      { learner: learner }
      {
        visual-score: visual-score,
        auditory-score: auditory-score,
        kinesthetic-score: kinesthetic-score,
        reading-score: reading-score,
        dominant-style: dominant-style,
        assessment-date: stacks-block-height
      }
    )
    
    ;; Update learner profile with dominant learning style
    (update-learner-learning-style learner dominant-style)
    
    (ok dominant-style)
  )
)

;; Private Functions

;; Update learner statistics after assessment
(define-private (update-learner-stats (learner principal) (new-score uint))
  (let (
    (current-data (unwrap-panic (map-get? learners { learner-id: learner })))
    (current-total (get total-assessments current-data))
    (current-avg (get average-score current-data))
    (new-total (+ current-total u1))
    (new-avg (/ (+ (* current-avg current-total) new-score) new-total))
  )
    (map-set learners
      { learner-id: learner }
      (merge current-data {
        total-assessments: new-total,
        average-score: new-avg
      })
    )
  )
)

;; Update competency levels for a learner
(define-private (update-competencies (learner principal) (competencies (list 10 (string-ascii 50))) (score uint))
  (fold update-single-competency competencies learner)
)

;; Update a single competency
(define-private (update-single-competency (competency (string-ascii 50)) (learner principal))
  (let (
    (current-data (default-to 
      { current-level: u1, assessments-count: u0, last-updated: u0, improvement-trend: 0 }
      (map-get? learner-competencies { learner: learner, competency: competency })))
    (new-count (+ (get assessments-count current-data) u1))
    ;; Replace min function with conditional logic to cap at level 5
    (proposed-level (+ (get current-level current-data) u1))
    (new-level (if (> proposed-level u5) u5 proposed-level))
  )
    (map-set learner-competencies
      { learner: learner, competency: competency }
      (merge current-data {
        current-level: new-level,
        assessments-count: new-count,
        last-updated: stacks-block-height,
        improvement-trend: (if (> new-level (get current-level current-data)) 1 0)
      })
    )
    learner
  )
)

;; Update learner's learning style
(define-private (update-learner-learning-style (learner principal) (style (string-ascii 20)))
  (let ((current-data (unwrap-panic (map-get? learners { learner-id: learner }))))
    (map-set learners
      { learner-id: learner }
      (merge current-data { learning-style: style })
    )
  )
)

;; Determine dominant learning style
(define-private (determine-dominant-style (visual uint) (auditory uint) (kinesthetic uint) (reading uint))
  (if (and (>= visual auditory) (>= visual kinesthetic) (>= visual reading))
    "visual"
    (if (and (>= auditory kinesthetic) (>= auditory reading))
      "auditory"
      (if (>= kinesthetic reading)
        "kinesthetic"
        "reading"
      )
    )
  )
)

;; Helper function to find maximum of four values using conditional logic
(define-private (max-of-four (a uint) (b uint) (c uint) (d uint))
  (let (
    (max-ab (if (>= a b) a b))
    (max-cd (if (>= c d) c d))
  )
    (if (>= max-ab max-cd) max-ab max-cd)
  )
)

;; Read-only Functions

;; Get learner profile
(define-read-only (get-learner (learner principal))
  (map-get? learners { learner-id: learner })
)

;; Get assessment details
(define-read-only (get-assessment (assessment-id uint))
  (map-get? assessments { assessment-id: assessment-id })
)

;; Get learner's competency level
(define-read-only (get-competency-level (learner principal) (competency (string-ascii 50)))
  (map-get? learner-competencies { learner: learner, competency: competency })
)

;; Get learning style assessment
(define-read-only (get-learning-style (learner principal))
  (map-get? learning-style-scores { learner: learner })
)

;; Get total number of assessments
(define-read-only (get-total-assessments)
  (var-get assessment-counter)
)

;; Get learner's assessment history (simplified - returns count and average)
(define-read-only (get-learner-stats (learner principal))
  (let ((learner-data (map-get? learners { learner-id: learner })))
    (match learner-data
      data (some {
        total-assessments: (get total-assessments data),
        average-score: (get average-score data),
        learning-style: (get learning-style data)
      })
      none
    )
  )
)
