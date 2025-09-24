;; Student Information System Integration Contract
;; Manages student enrollment, grades, attendance, and parent communication

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-grade (err u103))

;; Data Variables
(define-data-var next-student-id uint u1)

;; Data Maps
(define-map students
  { student-id: uint }
  {
    name: (string-ascii 100),
    email: (string-ascii 100),
    enrollment-date: uint,
    status: (string-ascii 20),
    parent-contact: (string-ascii 100)
  }
)

(define-map grades
  { student-id: uint, subject: (string-ascii 50) }
  {
    grade: uint,
    credit-hours: uint,
    semester: (string-ascii 20),
    instructor: (string-ascii 100)
  }
)

(define-map attendance
  { student-id: uint, date: uint }
  {
    status: (string-ascii 10),
    class-period: uint,
    notes: (string-ascii 200)
  }
)

(define-map parent-communications
  { student-id: uint, message-id: uint }
  {
    message: (string-ascii 500),
    sender: principal,
    timestamp: uint,
    priority: (string-ascii 10)
  }
)

;; Public Functions

;; Enroll a new student
(define-public (enroll-student (name (string-ascii 100)) (email (string-ascii 100)) (parent-contact (string-ascii 100)))
  (let
    (
      (student-id (var-get next-student-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? students {student-id: student-id})) err-already-exists)
    
    (map-set students
      {student-id: student-id}
      {
        name: name,
        email: email,
        enrollment-date: stacks-block-height,
        status: "active",
        parent-contact: parent-contact
      }
    )
    
    (var-set next-student-id (+ student-id u1))
    (ok student-id)
  )
)

;; Record a grade for a student
(define-public (record-grade (student-id uint) (subject (string-ascii 50)) (grade uint) (credit-hours uint) (semester (string-ascii 20)) (instructor (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? students {student-id: student-id})) err-not-found)
    (asserts! (<= grade u100) err-invalid-grade)
    
    (map-set grades
      {student-id: student-id, subject: subject}
      {
        grade: grade,
        credit-hours: credit-hours,
        semester: semester,
        instructor: instructor
      }
    )
    
    (ok true)
  )
)

;; Record attendance for a student
(define-public (record-attendance (student-id uint) (date uint) (status (string-ascii 10)) (class-period uint) (notes (string-ascii 200)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? students {student-id: student-id})) err-not-found)
    
    (map-set attendance
      {student-id: student-id, date: date}
      {
        status: status,
        class-period: class-period,
        notes: notes
      }
    )
    
    (ok true)
  )
)

;; Send communication to parents
(define-public (send-parent-communication (student-id uint) (message-id uint) (message (string-ascii 500)) (priority (string-ascii 10)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? students {student-id: student-id})) err-not-found)
    
    (map-set parent-communications
      {student-id: student-id, message-id: message-id}
      {
        message: message,
        sender: tx-sender,
        timestamp: stacks-block-height,
        priority: priority
      }
    )
    
    (ok true)
  )
)

;; Update student status
(define-public (update-student-status (student-id uint) (new-status (string-ascii 20)))
  (let
    (
      (student (unwrap! (map-get? students {student-id: student-id}) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set students
      {student-id: student-id}
      (merge student {status: new-status})
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get student information
(define-read-only (get-student (student-id uint))
  (map-get? students {student-id: student-id})
)

;; Get student grade for a subject
(define-read-only (get-grade (student-id uint) (subject (string-ascii 50)))
  (map-get? grades {student-id: student-id, subject: subject})
)

;; Get student attendance for a specific date
(define-read-only (get-attendance (student-id uint) (date uint))
  (map-get? attendance {student-id: student-id, date: date})
)

;; Get parent communication
(define-read-only (get-parent-communication (student-id uint) (message-id uint))
  (map-get? parent-communications {student-id: student-id, message-id: message-id})
)

;; Get next student ID
(define-read-only (get-next-student-id)
  (var-get next-student-id)
)


;; title: student-enrollment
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

