;; Food Security Coordinator
;; Manages food pantry inventory, distribution, meal programs, and nutrition education

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-unauthorized (err u302))
(define-constant err-invalid-input (err u303))
(define-constant err-insufficient-inventory (err u304))
(define-constant err-already-registered (err u305))
(define-constant err-not-active (err u306))

;; Data Variables
(define-data-var pantry-counter uint u0)
(define-data-var donation-counter uint u0)
(define-data-var meal-program-counter uint u0)
(define-data-var education-program-counter uint u0)
(define-data-var advocacy-campaign-counter uint u0)

;; Data Maps

;; Food pantries
(define-map pantries
  uint
  {
    name: (string-ascii 100),
    location: (string-ascii 150),
    manager: principal,
    capacity: uint,
    current-inventory: uint,
    total-distributed: uint,
    active: bool,
    registered-at: uint
  }
)

;; Beneficiaries
(define-map beneficiaries
  principal
  {
    registered-at: uint,
    household-size: uint,
    last-assistance: uint,
    total-assistance-received: uint,
    active: bool,
    education-participation: uint
  }
)

;; Donations
(define-map donations
  uint
  {
    donor: principal,
    pantry-id: uint,
    donation-type: (string-ascii 50),
    quantity: uint,
    monetary-value: uint,
    recorded-at: uint,
    accepted: bool
  }
)

;; Food distributions
(define-map distributions
  { pantry-id: uint, beneficiary: principal, timestamp: uint }
  {
    quantity: uint,
    food-type: (string-ascii 50),
    distributed-by: principal
  }
)

;; Meal programs
(define-map meal-programs
  uint
  {
    name: (string-ascii 100),
    location: (string-ascii 150),
    coordinator: principal,
    schedule: (string-ascii 100),
    meal-type: (string-ascii 50),
    capacity: uint,
    participants-served: uint,
    active: bool,
    created-at: uint
  }
)

;; Volunteer assignments
(define-map volunteers
  { program-id: uint, volunteer: principal }
  {
    assigned-at: uint,
    role: (string-ascii 50),
    hours-contributed: uint,
    active: bool
  }
)

;; Meal program attendance
(define-map meal-attendance
  { program-id: uint, beneficiary: principal, date: uint }
  {
    attended: bool,
    meal-received: bool
  }
)

;; Education programs
(define-map education-programs
  uint
  {
    title: (string-ascii 100),
    topic: (string-ascii 50),
    instructor: principal,
    schedule: (string-ascii 100),
    max-participants: uint,
    enrolled: uint,
    completed: bool,
    created-at: uint
  }
)

;; Education participation
(define-map education-participation
  { program-id: uint, participant: principal }
  {
    enrolled-at: uint,
    completed: bool,
    certificate-earned: bool
  }
)

;; Advocacy campaigns
(define-map advocacy-campaigns
  uint
  {
    name: (string-ascii 100),
    goal: (string-ascii 200),
    organizer: principal,
    target-signatures: uint,
    current-signatures: uint,
    active: bool,
    created-at: uint
  }
)

;; Campaign supporters
(define-map campaign-supporters
  { campaign-id: uint, supporter: principal }
  {
    signed-at: uint,
    testimonial: (string-ascii 200)
  }
)

;; Pantry inventory items
(define-map pantry-inventory
  { pantry-id: uint, item-type: (string-ascii 50) }
  {
    quantity: uint,
    last-updated: uint,
    expiry-tracking: bool
  }
)

;; Read-only functions

(define-read-only (get-pantry (pantry-id uint))
  (map-get? pantries pantry-id)
)

(define-read-only (get-beneficiary (beneficiary principal))
  (map-get? beneficiaries beneficiary)
)

(define-read-only (get-donation (donation-id uint))
  (map-get? donations donation-id)
)

(define-read-only (get-meal-program (program-id uint))
  (map-get? meal-programs program-id)
)

(define-read-only (get-education-program (program-id uint))
  (map-get? education-programs program-id)
)

(define-read-only (get-advocacy-campaign (campaign-id uint))
  (map-get? advocacy-campaigns campaign-id)
)

(define-read-only (get-volunteer-info (program-id uint) (volunteer principal))
  (map-get? volunteers { program-id: program-id, volunteer: volunteer })
)

(define-read-only (get-pantry-count)
  (var-get pantry-counter)
)

(define-read-only (is-beneficiary-registered (beneficiary principal))
  (match (map-get? beneficiaries beneficiary)
    beneficiary-data (get active beneficiary-data)
    false
  )
)

;; Public functions

;; Register a food pantry
(define-public (register-pantry
  (name (string-ascii 100))
  (location (string-ascii 150))
  (capacity uint)
)
  (let
    (
      (pantry-id (+ (var-get pantry-counter) u1))
    )
    (asserts! (> capacity u0) err-invalid-input)
    (var-set pantry-counter pantry-id)
    (ok (map-set pantries pantry-id
      {
        name: name,
        location: location,
        manager: tx-sender,
        capacity: capacity,
        current-inventory: u0,
        total-distributed: u0,
        active: true,
        registered-at: stacks-block-height
      }
    ))
  )
)

;; Register a beneficiary
(define-public (register-beneficiary (household-size uint))
  (begin
    (asserts! (is-none (map-get? beneficiaries tx-sender)) err-already-registered)
    (asserts! (> household-size u0) err-invalid-input)
    (ok (map-set beneficiaries tx-sender
      {
        registered-at: stacks-block-height,
        household-size: household-size,
        last-assistance: u0,
        total-assistance-received: u0,
        active: true,
        education-participation: u0
      }
    ))
  )
)

;; Record a donation
(define-public (record-donation
  (pantry-id uint)
  (donation-type (string-ascii 50))
  (quantity uint)
  (monetary-value uint)
)
  (let
    (
      (donation-id (+ (var-get donation-counter) u1))
      (pantry (unwrap! (map-get? pantries pantry-id) err-not-found))
    )
    (asserts! (get active pantry) err-not-active)
    (asserts! (> quantity u0) err-invalid-input)
    (var-set donation-counter donation-id)
    (map-set donations donation-id
      {
        donor: tx-sender,
        pantry-id: pantry-id,
        donation-type: donation-type,
        quantity: quantity,
        monetary-value: monetary-value,
        recorded-at: stacks-block-height,
        accepted: true
      }
    )
    (ok (map-set pantries pantry-id
      (merge pantry { current-inventory: (+ (get current-inventory pantry) quantity) })
    ))
  )
)

;; Distribute food to beneficiary
(define-public (distribute-food
  (pantry-id uint)
  (beneficiary principal)
  (quantity uint)
  (food-type (string-ascii 50))
)
  (let
    (
      (pantry (unwrap! (map-get? pantries pantry-id) err-not-found))
      (beneficiary-data (unwrap! (map-get? beneficiaries beneficiary) err-not-found))
    )
    (asserts! (is-eq tx-sender (get manager pantry)) err-unauthorized)
    (asserts! (get active beneficiary-data) err-not-active)
    (asserts! (>= (get current-inventory pantry) quantity) err-insufficient-inventory)
    (map-set distributions
      { pantry-id: pantry-id, beneficiary: beneficiary, timestamp: stacks-block-height }
      {
        quantity: quantity,
        food-type: food-type,
        distributed-by: tx-sender
      }
    )
    (map-set pantries pantry-id
      (merge pantry {
        current-inventory: (- (get current-inventory pantry) quantity),
        total-distributed: (+ (get total-distributed pantry) quantity)
      })
    )
    (ok (map-set beneficiaries beneficiary
      (merge beneficiary-data {
        last-assistance: stacks-block-height,
        total-assistance-received: (+ (get total-assistance-received beneficiary-data) quantity)
      })
    ))
  )
)

;; Create meal program
(define-public (create-meal-program
  (name (string-ascii 100))
  (location (string-ascii 150))
  (schedule (string-ascii 100))
  (meal-type (string-ascii 50))
  (capacity uint)
)
  (let
    (
      (program-id (+ (var-get meal-program-counter) u1))
    )
    (asserts! (> capacity u0) err-invalid-input)
    (var-set meal-program-counter program-id)
    (ok (map-set meal-programs program-id
      {
        name: name,
        location: location,
        coordinator: tx-sender,
        schedule: schedule,
        meal-type: meal-type,
        capacity: capacity,
        participants-served: u0,
        active: true,
        created-at: stacks-block-height
      }
    ))
  )
)

;; Assign volunteer
(define-public (assign-volunteer
  (program-id uint)
  (volunteer principal)
  (role (string-ascii 50))
)
  (let
    (
      (program (unwrap! (map-get? meal-programs program-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get coordinator program)) err-unauthorized)
    (ok (map-set volunteers
      { program-id: program-id, volunteer: volunteer }
      {
        assigned-at: stacks-block-height,
        role: role,
        hours-contributed: u0,
        active: true
      }
    ))
  )
)

;; Record meal attendance
(define-public (record-meal-attendance
  (program-id uint)
  (beneficiary principal)
)
  (let
    (
      (program (unwrap! (map-get? meal-programs program-id) err-not-found))
      (beneficiary-data (unwrap! (map-get? beneficiaries beneficiary) err-not-found))
    )
    (asserts! (is-eq tx-sender (get coordinator program)) err-unauthorized)
    (map-set meal-attendance
      { program-id: program-id, beneficiary: beneficiary, date: stacks-block-height }
      {
        attended: true,
        meal-received: true
      }
    )
    (ok (map-set meal-programs program-id
      (merge program { participants-served: (+ (get participants-served program) u1) })
    ))
  )
)

;; Create education program
(define-public (create-education-program
  (title (string-ascii 100))
  (topic (string-ascii 50))
  (schedule (string-ascii 100))
  (max-participants uint)
)
  (let
    (
      (program-id (+ (var-get education-program-counter) u1))
    )
    (asserts! (> max-participants u0) err-invalid-input)
    (var-set education-program-counter program-id)
    (ok (map-set education-programs program-id
      {
        title: title,
        topic: topic,
        instructor: tx-sender,
        schedule: schedule,
        max-participants: max-participants,
        enrolled: u0,
        completed: false,
        created-at: stacks-block-height
      }
    ))
  )
)

;; Enroll in education program
(define-public (enroll-education-program (program-id uint))
  (let
    (
      (program (unwrap! (map-get? education-programs program-id) err-not-found))
      (beneficiary-data (unwrap! (map-get? beneficiaries tx-sender) err-not-found))
    )
    (asserts! (< (get enrolled program) (get max-participants program)) err-invalid-input)
    (map-set education-participation
      { program-id: program-id, participant: tx-sender }
      {
        enrolled-at: stacks-block-height,
        completed: false,
        certificate-earned: false
      }
    )
    (map-set education-programs program-id
      (merge program { enrolled: (+ (get enrolled program) u1) })
    )
    (ok (map-set beneficiaries tx-sender
      (merge beneficiary-data { education-participation: (+ (get education-participation beneficiary-data) u1) })
    ))
  )
)

;; Create advocacy campaign
(define-public (create-advocacy-campaign
  (name (string-ascii 100))
  (goal (string-ascii 200))
  (target-signatures uint)
)
  (let
    (
      (campaign-id (+ (var-get advocacy-campaign-counter) u1))
    )
    (asserts! (> target-signatures u0) err-invalid-input)
    (var-set advocacy-campaign-counter campaign-id)
    (ok (map-set advocacy-campaigns campaign-id
      {
        name: name,
        goal: goal,
        organizer: tx-sender,
        target-signatures: target-signatures,
        current-signatures: u0,
        active: true,
        created-at: stacks-block-height
      }
    ))
  )
)

;; Sign advocacy campaign
(define-public (sign-campaign
  (campaign-id uint)
  (testimonial (string-ascii 200))
)
  (let
    (
      (campaign (unwrap! (map-get? advocacy-campaigns campaign-id) err-not-found))
    )
    (asserts! (get active campaign) err-not-active)
    (asserts! (is-none (map-get? campaign-supporters { campaign-id: campaign-id, supporter: tx-sender })) err-already-registered)
    (map-set campaign-supporters
      { campaign-id: campaign-id, supporter: tx-sender }
      {
        signed-at: stacks-block-height,
        testimonial: testimonial
      }
    )
    (ok (map-set advocacy-campaigns campaign-id
      (merge campaign { current-signatures: (+ (get current-signatures campaign) u1) })
    ))
  )
)

;; Update pantry inventory
(define-public (update-inventory
  (pantry-id uint)
  (item-type (string-ascii 50))
  (quantity uint)
)
  (let
    (
      (pantry (unwrap! (map-get? pantries pantry-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get manager pantry)) err-unauthorized)
    (ok (map-set pantry-inventory
      { pantry-id: pantry-id, item-type: item-type }
      {
        quantity: quantity,
        last-updated: stacks-block-height,
        expiry-tracking: true
      }
    ))
  )
)

