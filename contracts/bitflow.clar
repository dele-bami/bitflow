;; Title: BitFlow Analytics Engine (BAE) - Next-Generation DeFi Intelligence Platform
;;
;; Summary:
;; BitFlow Analytics Engine represents the future of decentralized financial intelligence,
;; combining Bitcoin's unparalleled security with Stacks' advanced smart contract capabilities.
;; This protocol enables sophisticated analytics, governance, and reward mechanisms for
;; institutional-grade DeFi applications built on Bitcoin's robust foundation.
;;
;; Description:
;; BAE transforms how DeFi protocols handle data analytics and governance by introducing:
;; - Advanced Staking Mechanics: Multi-tiered staking system with time-weighted rewards
;; - Intelligent Governance: Proposal-driven decision making with weighted voting power  
;; - Dynamic Reward Distribution: Automated yield generation based on participation metrics
;; - Enterprise Security: Bitcoin-finalized transactions with emergency safeguards
;; - Scalable Architecture: Gas-optimized operations supporting high-throughput analytics
;;
;; The protocol serves as the backbone for decentralized data analysis, enabling participants
;; to stake STX tokens, earn analytics tokens, and govern protocol upgrades while maintaining
;; full custody of their assets through Bitcoin's security guarantees.

;; TOKEN DEFINITIONS

(define-fungible-token ANALYTICS-TOKEN u0)

;; PROTOCOL CONSTANTS

(define-constant CONTRACT-OWNER tx-sender)

;; Error Constants
(define-constant ERR-NOT-AUTHORIZED (err u1000))
(define-constant ERR-INVALID-PROTOCOL (err u1001))
(define-constant ERR-INVALID-AMOUNT (err u1002))
(define-constant ERR-INSUFFICIENT-STX (err u1003))
(define-constant ERR-COOLDOWN-ACTIVE (err u1004))
(define-constant ERR-NO-STAKE (err u1005))
(define-constant ERR-BELOW-MINIMUM (err u1006))
(define-constant ERR-PAUSED (err u1007))

;; PROTOCOL CONFIGURATION VARIABLES

(define-data-var contract-paused bool false)
(define-data-var emergency-mode bool false)
(define-data-var stx-pool uint u0)
(define-data-var base-reward-rate uint u500) ;; 5% base annual rate (100 = 1%)
(define-data-var bonus-rate uint u100) ;; 1% bonus for extended staking
(define-data-var minimum-stake uint u1000000) ;; Minimum stake: 1M uSTX
(define-data-var cooldown-period uint u1440) ;; 24-hour cooldown period
(define-data-var proposal-count uint u0)

;; DATA STRUCTURES

;; Governance Proposals
(define-map Proposals
  { proposal-id: uint }
  {
    creator: principal,
    description: (string-utf8 256),
    start-block: uint,
    end-block: uint,
    executed: bool,
    votes-for: uint,
    votes-against: uint,
    minimum-votes: uint,
  }
)

;; User Portfolio Positions
(define-map UserPositions
  principal
  {
    total-collateral: uint,
    total-debt: uint,
    health-factor: uint,
    last-updated: uint,
    stx-staked: uint,
    analytics-tokens: uint,
    voting-power: uint,
    tier-level: uint,
    rewards-multiplier: uint,
  }
)

;; Staking Position Details
(define-map StakingPositions
  principal
  {
    amount: uint,
    start-block: uint,
    last-claim: uint,
    lock-period: uint,
    cooldown-start: (optional uint),
    accumulated-rewards: uint,
  }
)

;; Tier Configuration System
(define-map TierLevels
  uint
  {
    minimum-stake: uint,
    reward-multiplier: uint,
    features-enabled: (list 10 bool),
  }
)

;; PRIVATE UTILITY FUNCTIONS

;; Determines user tier based on total staked amount
(define-private (get-tier-info (stake-amount uint))
  (if (>= stake-amount u10000000)
    {
      tier-level: u3,
      reward-multiplier: u200,
    } ;; Platinum Tier: 10M+ STX, 2x rewards
    (if (>= stake-amount u5000000)
      {
        tier-level: u2,
        reward-multiplier: u150,
      } ;; Gold Tier: 5M+ STX, 1.5x rewards
      {
        tier-level: u1,
        reward-multiplier: u100,
      } ;; Silver Tier: 1M+ STX, 1x rewards
    )
  )
)

;; Calculates time-lock bonus multiplier
(define-private (calculate-lock-multiplier (lock-period uint))
  (if (>= lock-period u8640) ;; 60-day lock period
    u150 ;; 1.5x bonus multiplier
    (if (>= lock-period u4320) ;; 30-day lock period
      u125 ;; 1.25x bonus multiplier
      u100 ;; No lock bonus
    )
  )
)

;; Computes accumulated rewards for staking position
(define-private (calculate-rewards
    (user principal)
    (blocks uint)
  )
  (let (
      (staking-position (unwrap! (map-get? StakingPositions user) u0))
      (user-position (unwrap! (map-get? UserPositions user) u0))
      (stake-amount (get amount staking-position))
      (base-rate (var-get base-reward-rate))
      (multiplier (get rewards-multiplier user-position))
    )
    ;; Formula: (stake * rate * multiplier * blocks) / total_blocks_per_year
    (/ (* (* (* stake-amount base-rate) multiplier) blocks) u14400000)
  )
)

;; Validates proposal description format
(define-private (is-valid-description (desc (string-utf8 256)))
  (and
    (>= (len desc) u10) ;; Minimum 10 characters
    (<= (len desc) u256) ;; Maximum 256 characters
  )
)

;; Validates lock period options
(define-private (is-valid-lock-period (lock-period uint))
  (or
    (is-eq lock-period u0) ;; No lock
    (is-eq lock-period u4320) ;; 30-day lock
    (is-eq lock-period u8640) ;; 60-day lock
  )
)

;; Validates voting period duration
(define-private (is-valid-voting-period (period uint))
  (and
    (>= period u100) ;; Minimum 100 blocks (~8 hours)
    (<= period u2880) ;; Maximum 2880 blocks (~24 hours)
  )
)

;; PUBLIC FUNCTIONS - CORE PROTOCOL OPERATIONS

;; Initialize protocol with tier system configuration
(define-public (initialize-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    ;; Configure Silver Tier (Entry Level)
    (map-set TierLevels u1 {
      minimum-stake: u1000000, ;; 1M uSTX minimum
      reward-multiplier: u100, ;; 1x base rewards
      features-enabled: (list true false false false false false false false false false),
    })
    ;; Configure Gold Tier (Intermediate Level)
    (map-set TierLevels u2 {
      minimum-stake: u5000000, ;; 5M uSTX minimum
      reward-multiplier: u150, ;; 1.5x rewards
      features-enabled: (list true true true false false false false false false false),
    })
    ;; Configure Platinum Tier (Premium Level)
    (map-set TierLevels u3 {
      minimum-stake: u10000000, ;; 10M uSTX minimum
      reward-multiplier: u200, ;; 2x rewards
      features-enabled: (list true true true true true false false false false false),
    })
    (ok true)
  )
)

;; Stake STX tokens with optional lock period for enhanced rewards
(define-public (stake-stx
    (amount uint)
    (lock-period uint)
  )
  (let ((current-position (default-to {
      total-collateral: u0,
      total-debt: u0,
      health-factor: u0,
      last-updated: u0,
      stx-staked: u0,
      analytics-tokens: u0,
      voting-power: u0,
      tier-level: u0,
      rewards-multiplier: u100,
    }
      (map-get? UserPositions tx-sender)
    )))
    ;; Validation checks
    (asserts! (is-valid-lock-period lock-period) ERR-INVALID-PROTOCOL)
    (asserts! (not (var-get contract-paused)) ERR-PAUSED)
    (asserts! (>= amount (var-get minimum-stake)) ERR-BELOW-MINIMUM)
    ;; Execute STX transfer to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    ;; Calculate new tier level and reward multipliers
    (let (
        (new-total-stake (+ (get stx-staked current-position) amount))
        (tier-info (get-tier-info new-total-stake))
        (lock-multiplier (calculate-lock-multiplier lock-period))
      )
      ;; Create/update staking position
      (map-set StakingPositions tx-sender {
        amount: amount,
        start-block: stacks-block-height,
        last-claim: stacks-block-height,
        lock-period: lock-period,
        cooldown-start: none,
        accumulated-rewards: u0,
      })
      ;; Update user position with enhanced tier benefits
      (map-set UserPositions tx-sender
        (merge current-position {
          stx-staked: new-total-stake,
          tier-level: (get tier-level tier-info),
          rewards-multiplier: (* (get reward-multiplier tier-info) lock-multiplier),
        })
      )
      ;; Update global STX pool
      (var-set stx-pool (+ (var-get stx-pool) amount))
      (ok true)
    )
  )
)

;; Initiate unstaking process with mandatory cooldown period
(define-public (initiate-unstake (amount uint))
  (let (
      (staking-position (unwrap! (map-get? StakingPositions tx-sender) ERR-NO-STAKE))
      (current-amount (get amount staking-position))
    )
    ;; Validation checks
    (asserts! (>= current-amount amount) ERR-INSUFFICIENT-STX)
    (asserts! (is-none (get cooldown-start staking-position)) ERR-COOLDOWN-ACTIVE)
    ;; Activate cooldown period
    (map-set StakingPositions tx-sender
      (merge staking-position { cooldown-start: (some stacks-block-height) })
    )
    (ok true)
  )
)

;; Complete unstaking after cooldown period expires
(define-public (complete-unstake)
  (let (
      (staking-position (unwrap! (map-get? StakingPositions tx-sender) ERR-NO-STAKE))
      (cooldown-start (unwrap! (get cooldown-start staking-position) ERR-NOT-AUTHORIZED))
    )
    ;; Verify cooldown period completion
    (asserts!
      (>= (- stacks-block-height cooldown-start) (var-get cooldown-period))
      ERR-COOLDOWN-ACTIVE
    )
    ;; Return STX tokens to user
    (try! (as-contract (stx-transfer? (get amount staking-position) tx-sender tx-sender)))
    ;; Remove staking position
    (map-delete StakingPositions tx-sender)
    (ok true)
  )
)

;; GOVERNANCE FUNCTIONS

;; Create new governance proposal (requires minimum voting power)
(define-public (create-proposal
    (description (string-utf8 256))
    (voting-period uint)
  )
  (let (
      (user-position (unwrap! (map-get? UserPositions tx-sender) ERR-NOT-AUTHORIZED))
      (proposal-id (+ (var-get proposal-count) u1))
    )
    ;; Authorization and validation checks
    (asserts! (>= (get voting-power user-position) u1000000) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-description description) ERR-INVALID-PROTOCOL)
    (asserts! (is-valid-voting-period voting-period) ERR-INVALID-PROTOCOL)
    ;; Create proposal record
    (map-set Proposals { proposal-id: proposal-id } {
      creator: tx-sender,
      description: description,
      start-block: stacks-block-height,
      end-block: (+ stacks-block-height voting-period),
      executed: false,
      votes-for: u0,
      votes-against: u0,
      minimum-votes: u1000000,
    })
    ;; Update proposal counter
    (var-set proposal-count proposal-id)
    (ok proposal-id)
  )
)

;; Cast weighted vote on active proposal
(define-public (vote-on-proposal
    (proposal-id uint)
    (vote-for bool)
  )
  (let (
      (proposal (unwrap! (map-get? Proposals { proposal-id: proposal-id })
        ERR-INVALID-PROTOCOL
      ))
      (user-position (unwrap! (map-get? UserPositions tx-sender) ERR-NOT-AUTHORIZED))
      (voting-power (get voting-power user-position))
      (max-proposal-id (var-get proposal-count))
    )
    ;; Validation checks
    (asserts! (< stacks-block-height (get end-block proposal)) ERR-NOT-AUTHORIZED)
    (asserts! (and (> proposal-id u0) (<= proposal-id max-proposal-id))
      ERR-INVALID-PROTOCOL
    )
    ;; Update vote tallies
    (map-set Proposals { proposal-id: proposal-id }
      (merge proposal {
        votes-for: (if vote-for
          (+ (get votes-for proposal) voting-power)
          (get votes-for proposal)
        ),
        votes-against: (if vote-for
          (get votes-against proposal)
          (+ (get votes-against proposal) voting-power)
        ),
      })
    )
    (ok true)
  )
)

;; ADMINISTRATIVE FUNCTIONS

;; Emergency pause contract operations
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Resume normal contract operations
(define-public (resume-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused false)
    (ok true)
  )
)

;; READ-ONLY FUNCTIONS - PROTOCOL DATA ACCESS

;; Get contract owner address
(define-read-only (get-contract-owner)
  (ok CONTRACT-OWNER)
)

;; Get total STX pool balance
(define-read-only (get-stx-pool)
  (ok (var-get stx-pool))
)

;; Get total number of governance proposals
(define-read-only (get-proposal-count)
  (ok (var-get proposal-count))
)
