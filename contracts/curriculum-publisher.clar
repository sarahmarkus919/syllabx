;; SyllabX - Blockchain Curriculum Publishing System
;; A transparent syllabus management system for educational content

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CURRICULUM-NOT-FOUND (err u101))
(define-constant ERR-INSTRUCTOR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-ENROLLED (err u103))
(define-constant ERR-NOT-ENROLLED (err u104))
(define-constant ERR-ALREADY-COMPLETED (err u105))
(define-constant ERR-INVALID-STATUS (err u106))
(define-constant ERR-INVALID-DURATION (err u107))
(define-constant ERR-EMPTY-TITLE (err u108))
(define-constant ERR-VOTING-CLOSED (err u109))
(define-constant ERR-ALREADY-VOTED (err u110))

;; Status constants
(define-constant STATUS-DRAFT u0)
(define-constant STATUS-PUBLISHED u1)
(define-constant STATUS-ARCHIVED u2)
(define-constant STATUS-PENDING-APPROVAL u3)

;; Data variables
(define-data-var curriculum-id-nonce uint u0)
(define-data-var instructor-id-nonce uint u0)
(define-data-var contract-owner principal tx-sender)

;; Data structures
(define-map curricula 
  { curriculum-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    instructor-id: uint,
    duration: uint,
    prerequisites: (list 10 uint),
    learning-objectives: (list 20 (string-ascii 100)),
    status: uint,
    created-at: uint,
    updated-at: uint,
    votes-for: uint,
    votes-against: uint,
    total-enrolled: uint,
    total-completed: uint
  }
)

(define-map instructors
  { instructor-id: uint }
  {
    instructor: principal,
    name: (string-ascii 50),
    credentials: (string-ascii 200),
    verified: bool,
    reputation-score: uint,
    total-curricula: uint,
    created-at: uint
  }
)

(define-map enrollments
  { curriculum-id: uint, student: principal }
  {
    enrolled-at: uint,
    progress: uint,
    completed: bool,
    completion-date: (optional uint),
    certificate-issued: bool
  }
)

(define-map curriculum-votes
  { curriculum-id: uint, voter: principal }
  {
    vote: bool,
    voted-at: uint
  }
)

(define-map instructor-principals
  { instructor: principal }
  { instructor-id: uint }
)

;; Private functions
(define-private (is-contract-owner)
  (is-eq tx-sender (var-get contract-owner))
)

(define-private (is-instructor (instructor-id uint))
  (match (map-get? instructors { instructor-id: instructor-id })
    instructor-data (is-eq tx-sender (get instructor instructor-data))
    false
  )
)

(define-private (is-valid-status (status uint))
  (or (is-eq status STATUS-DRAFT)
      (or (is-eq status STATUS-PUBLISHED)
          (or (is-eq status STATUS-ARCHIVED)
              (is-eq status STATUS-PENDING-APPROVAL))))
)

(define-private (increment-curriculum-nonce)
  (let ((current-nonce (var-get curriculum-id-nonce)))
    (var-set curriculum-id-nonce (+ current-nonce u1))
    (+ current-nonce u1)
  )
)

(define-private (increment-instructor-nonce)
  (let ((current-nonce (var-get instructor-id-nonce)))
    (var-set instructor-id-nonce (+ current-nonce u1))
    (+ current-nonce u1)
  )
)

;; Public functions

;; Register a new instructor
(define-public (register-instructor (name (string-ascii 50)) (credentials (string-ascii 200)))
  (let (
    (new-instructor-id (increment-instructor-nonce))
  )
    (asserts! (> (len name) u0) ERR-EMPTY-TITLE)
    (map-set instructors
      { instructor-id: new-instructor-id }
      {
        instructor: tx-sender,
        name: name,
        credentials: credentials,
        verified: false,
        reputation-score: u0,
        total-curricula: u0,
        created-at: stacks-block-height
      }
    )
    (map-set instructor-principals
      { instructor: tx-sender }
      { instructor-id: new-instructor-id }
    )
    (ok new-instructor-id)
  )
)

;; Verify an instructor (only contract owner)
(define-public (verify-instructor (instructor-id uint))
  (let (
    (instructor-data (unwrap! (map-get? instructors { instructor-id: instructor-id }) ERR-INSTRUCTOR-NOT-FOUND))
  )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set instructors
      { instructor-id: instructor-id }
      (merge instructor-data { verified: true })
    )
    (ok true)
  )
)

;; Publish a new curriculum
(define-public (publish-curriculum 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (duration uint)
  (prerequisites (list 10 uint))
  (learning-objectives (list 20 (string-ascii 100)))
)
  (let (
    (new-curriculum-id (increment-curriculum-nonce))
    (instructor-lookup (map-get? instructor-principals { instructor: tx-sender }))
    (instructor-id (get instructor-id (unwrap! instructor-lookup ERR-INSTRUCTOR-NOT-FOUND)))
  )
    (asserts! (> (len title) u0) ERR-EMPTY-TITLE)
    (asserts! (> duration u0) ERR-INVALID-DURATION)
    
    (map-set curricula
      { curriculum-id: new-curriculum-id }
      {
        title: title,
        description: description,
        instructor-id: instructor-id,
        duration: duration,
        prerequisites: prerequisites,
        learning-objectives: learning-objectives,
        status: STATUS-DRAFT,
        created-at: stacks-block-height,
        updated-at: stacks-block-height,
        votes-for: u0,
        votes-against: u0,
        total-enrolled: u0,
        total-completed: u0
      }
    )
    
    ;; Update instructor's curriculum count
    (let (
      (instructor-data (unwrap! (map-get? instructors { instructor-id: instructor-id }) ERR-INSTRUCTOR-NOT-FOUND))
    )
      (map-set instructors
        { instructor-id: instructor-id }
        (merge instructor-data { total-curricula: (+ (get total-curricula instructor-data) u1) })
      )
    )
    (ok new-curriculum-id)
  )
)

;; Update curriculum status
(define-public (update-curriculum-status (curriculum-id uint) (new-status uint))
  (let (
    (curriculum-data (unwrap! (map-get? curricula { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
    (instructor-id (get instructor-id curriculum-data))
  )
    (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)
    (asserts! (or (is-instructor instructor-id) (is-contract-owner)) ERR-NOT-AUTHORIZED)
    
    (map-set curricula
      { curriculum-id: curriculum-id }
      (merge curriculum-data 
        { 
          status: new-status,
          updated-at: stacks-block-height
        }
      )
    )
    (ok true)
  )
)

;; Enroll a student in a curriculum
(define-public (enroll-student (curriculum-id uint))
  (let (
    (curriculum-data (unwrap! (map-get? curricula { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
    (existing-enrollment (map-get? enrollments { curriculum-id: curriculum-id, student: tx-sender }))
  )
    (asserts! (is-eq (get status curriculum-data) STATUS-PUBLISHED) ERR-INVALID-STATUS)
    (asserts! (is-none existing-enrollment) ERR-ALREADY-ENROLLED)
    
    (map-set enrollments
      { curriculum-id: curriculum-id, student: tx-sender }
      {
        enrolled-at: stacks-block-height,
        progress: u0,
        completed: false,
        completion-date: none,
        certificate-issued: false
      }
    )
    
    ;; Update curriculum enrollment count
    (map-set curricula
      { curriculum-id: curriculum-id }
      (merge curriculum-data { total-enrolled: (+ (get total-enrolled curriculum-data) u1) })
    )
    (ok true)
  )
)

;; Mark curriculum completion for a student
(define-public (mark-completion (curriculum-id uint) (student principal))
  (let (
    (curriculum-data (unwrap! (map-get? curricula { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
    (enrollment-data (unwrap! (map-get? enrollments { curriculum-id: curriculum-id, student: student }) ERR-NOT-ENROLLED))
    (instructor-id (get instructor-id curriculum-data))
  )
    (asserts! (or (is-instructor instructor-id) (is-eq tx-sender student)) ERR-NOT-AUTHORIZED)
    (asserts! (not (get completed enrollment-data)) ERR-ALREADY-COMPLETED)
    
    (map-set enrollments
      { curriculum-id: curriculum-id, student: student }
      (merge enrollment-data 
        {
          progress: u100,
          completed: true,
          completion-date: (some stacks-block-height),
          certificate-issued: true
        }
      )
    )
    
    ;; Update curriculum completion count
    (map-set curricula
      { curriculum-id: curriculum-id }
      (merge curriculum-data { total-completed: (+ (get total-completed curriculum-data) u1) })
    )
    (ok true)
  )
)

;; Vote on curriculum approval
(define-public (vote-curriculum-approval (curriculum-id uint) (approve bool))
  (let (
    (curriculum-data (unwrap! (map-get? curricula { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
    (existing-vote (map-get? curriculum-votes { curriculum-id: curriculum-id, voter: tx-sender }))
  )
    (asserts! (is-eq (get status curriculum-data) STATUS-PENDING-APPROVAL) ERR-VOTING-CLOSED)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    
    (map-set curriculum-votes
      { curriculum-id: curriculum-id, voter: tx-sender }
      {
        vote: approve,
        voted-at: stacks-block-height
      }
    )
    
    (if approve
      (map-set curricula
        { curriculum-id: curriculum-id }
        (merge curriculum-data { votes-for: (+ (get votes-for curriculum-data) u1) })
      )
      (map-set curricula
        { curriculum-id: curriculum-id }
        (merge curriculum-data { votes-against: (+ (get votes-against curriculum-data) u1) })
      )
    )
    (ok true)
  )
)

;; Read-only functions

;; Get curriculum details
(define-read-only (get-curriculum (curriculum-id uint))
  (map-get? curricula { curriculum-id: curriculum-id })
)

;; Get instructor details
(define-read-only (get-instructor (instructor-id uint))
  (map-get? instructors { instructor-id: instructor-id })
)

;; Get instructor by principal
(define-read-only (get-instructor-by-principal (instructor principal))
  (match (map-get? instructor-principals { instructor: instructor })
    lookup-data (map-get? instructors { instructor-id: (get instructor-id lookup-data) })
    none
  )
)

;; Get student enrollment status
(define-read-only (get-student-enrollment (curriculum-id uint) (student principal))
  (map-get? enrollments { curriculum-id: curriculum-id, student: student })
)

;; Get curriculum statistics
(define-read-only (get-curriculum-stats (curriculum-id uint))
  (match (map-get? curricula { curriculum-id: curriculum-id })
    curriculum-data 
      (some {
        total-enrolled: (get total-enrolled curriculum-data),
        total-completed: (get total-completed curriculum-data),
        completion-rate: (if (> (get total-enrolled curriculum-data) u0)
                           (/ (* (get total-completed curriculum-data) u100) (get total-enrolled curriculum-data))
                           u0),
        votes-for: (get votes-for curriculum-data),
        votes-against: (get votes-against curriculum-data)
      })
    none
  )
)

;; Get current curriculum count
(define-read-only (get-curriculum-count)
  (var-get curriculum-id-nonce)
)

;; Get current instructor count
(define-read-only (get-instructor-count)
  (var-get instructor-id-nonce)
)

;; Check if user has voted on curriculum
(define-read-only (has-voted (curriculum-id uint) (voter principal))
  (is-some (map-get? curriculum-votes { curriculum-id: curriculum-id, voter: voter }))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; title: curriculum-publisher
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

