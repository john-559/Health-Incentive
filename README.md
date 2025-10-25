# WellnessPool - Decentralized Health Incentive Protocol

## Mission

WellnessPool creates financial incentives for healthy behaviors through blockchain technology. Members deposit STX when completing health activities, earning wellness credits that represent verified commitment to personal wellbeing.

## The Wellness Crisis

Traditional health apps lack real commitment mechanisms. WellnessPool solves this by:
- **Financial Commitment**: Real money deposits create accountability
- **Instant Rewards**: Earn tradeable wellness credits immediately
- **Community Verification**: Transparent, on-chain activity logs
- **Long-term Incentives**: Elite member bonuses for sustained participation

## How It Works

### 1. Log Health Activities
Deposit minimum 1.2 STX when completing wellness activities:
- Gym workouts or home exercise
- Meditation or mindfulness sessions
- Healthy meal preparation
- Preventive medical checkups
- Mental health therapy sessions
- Sleep quality tracking
- Hydration goals

### 2. Earn Wellness Credits
Receive credits equal to your deposit amount. These fungible tokens can be:
- Traded on DEXes
- Used for discounts with health partners
- Staked for additional rewards
- Redeemed for NFT wellness badges

### 3. Build Weekly Consistency
Log activities within 1,008 blocks (~7 days) of your previous activity to maintain weekly streaks. Consistency demonstrates sustainable health habits.

### 4. Achieve Elite Status
Deposit 21.6 STX total (18x minimum) to unlock elite incentive: 9.09% bonus wellness credits based on lifetime deposits.

## Token Utility

### Wellness Credits (Fungible Token)

**Earning**:
- 1:1 ratio with deposit amount
- Elite bonus at 18x threshold
- No burning mechanism

**Using**:
- Governance voting on protocol parameters
- Access to premium health content
- Discounts with partner gyms and clinics
- NFT badge minting
- DEX trading for liquidity

## Activity Categories

Track diverse wellness dimensions:

**Physical Health**:
- `"cardio-exercise"` - Running, cycling, swimming
- `"strength-training"` - Weight lifting, bodyweight exercises
- `"flexibility"` - Yoga, stretching, mobility work

**Mental Health**:
- `"meditation"` - Mindfulness practice
- `"therapy"` - Professional mental health sessions
- `"journaling"` - Reflective writing

**Nutrition**:
- `"meal-prep"` - Healthy cooking
- `"nutrition-tracking"` - Calorie/macro logging
- `"hydration"` - Water intake goals

**Preventive Care**:
- `"medical-checkup"` - Doctor visits
- `"dental-care"` - Dentist appointments
- `"vision-care"` - Eye exams

**Recovery**:
- `"quality-sleep"` - 7-9 hours nightly
- `"rest-day"` - Active recovery
- `"massage-therapy"` - Professional bodywork

## Technical Documentation

### Smart Contract Architecture

**Token**: `wellness-credits`
- Fungible token representing health commitment
- Minted 1:1 with deposits
- Tradeable and transferable

**Storage Maps**:
```clarity
member-health-stats {
  total-deposits: cumulative STX
  activities-logged: count of activities
  last-activity-block: most recent log
  elite-incentive-claimed: bonus status
  weekly-consistency: streak counter
}

activity-journal {
  member: participant address
  deposit-value: STX amount
  logged-at: block height
  badge-id: unique activity ID
  activity-category: optional type
}
```

### Core Functions

**Member Functions**:
```clarity
;; Log wellness activity with deposit
(log-health-activity amount category)

;; Claim elite member bonus
(claim-elite-incentive)
```

**Admin Functions**:
```clarity
;; Update minimum deposit requirement
(configure-min-deposit new-amount)

;; Emergency freeze protocol
(toggle-protocol-freeze)

;; Withdraw for verified activities or treasury
(withdraw-pool-funds amount)
```

**Query Functions**:
```clarity
;; Get member's complete profile
(get-member-profile address)

;; Lookup specific activity
(get-activity-details id)

;; Platform statistics
(pool-metrics)
```

### Configuration Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| min-deposit | 1.2 STX | Minimum per activity |
| elite-member-factor | 18x | Threshold multiplier |
| wellness-boost | 11 | Bonus divisor (9.09%) |
| week-blocks | 1008 | ~7 days for consistency |

## Usage Examples

### Log Activity (CLI)
```bash
clarinet contracts call wellness-pool log-health-activity u1200000 (some "cardio-exercise")
```

### Check Your Stats
```bash
clarinet contracts call wellness-pool get-member-profile 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
```

### Claim Elite Bonus
```bash
clarinet contracts call wellness-pool claim-elite-incentive
```

### Web3 Integration
```typescript
import { openContractCall } from '@stacks/connect';
import { uintCV, someCV, stringAsciiCV } from '@stacks/transactions';

const logActivity = async (amount: number, category: string) => {
  await openContractCall({
    contractAddress: 'SP...',
    contractName: 'wellness-pool',
    functionName: 'log-health-activity',
    functionArgs: [
      uintCV(amount),
      someCV(stringAsciiCV(category))
    ],
    onFinish: ({ txId }) => {
      console.log('Activity logged:', txId);
      // Update UI with new wellness credits
    }
  });
};
```

## Error Reference

| Code | Name | Resolution |
|------|------|------------|
| u600 | No permission | Admin-only operation |
| u601 | Deposit too small | Meet minimum requirement |
| u603 | Incentive already used | One-time elite bonus |
| u605 | Protocol frozen | Wait for unfreeze |
| u607 | Insufficient credits | Need 18x minimum total |
| u609 | Member not found | No activity history |
| u610 | Null amount | Must be greater than zero |

## Health Partner Integrations

WellnessPool partners with health providers for credit redemption:

**Fitness Centers**: Discounted memberships with wellness credits
**Nutritionists**: Consultation fees payable in credits
**Mental Health Apps**: Premium subscription access
**Wearable Devices**: Hardware discounts for token holders
**Telemedicine**: Virtual appointment credits

## Use Cases

### Corporate Wellness Programs
Companies deposit on behalf of employees, rewarding healthy behaviors with refundable stakes plus bonuses.

### Insurance Incentives
Health insurers offer premium discounts for verified wellness credit accumulation.

### Fitness Challenges
Communities create group challenges with pooled stakes and winner distributions.

### Preventive Care Rewards
Healthcare systems incentivize regular checkups and screenings through credit bonuses.

## Security & Privacy

- **Data Minimization**: Only deposits and categories on-chain, no personal health data
- **Pseudonymous**: Addresses don't reveal identity
- **Immutable Manager**: Set at deployment (recommend DAO governance)
- **Emergency Freeze**: Stop activities during security incidents
- **One-Time Bonuses**: Elite incentives prevent gaming

## Roadmap

### Q4 2025 (Current)
- ✅ Core activity logging and credit system
- ✅ Weekly consistency tracking
- ✅ Elite member incentives

### Q1 2026
- Wearable device integrations
- Oracle-based verification
- NFT wellness badges
- Partner marketplace launch

### Q2 2026
- Mobile app with camera uploads
- Group challenge mechanics
- Insurance provider partnerships
- DAO governance transition

### Q3 2026
- Zero-knowledge proof verification
- Cross-chain credit bridges
- Enterprise B2B solutions
- Predictive health analytics

## Testing

```bash
# Full test suite
clarinet test

# Integration tests
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet
```

Coverage includes:
- Activity logging with various deposits and categories
- Weekly consistency calculation across time gaps
- Elite incentive eligibility and claiming
- Admin controls and access restrictions
- Edge cases and error conditions

## Community

- **Discord**: discord.gg/wellnesspool
- **Twitter**: @WellnessPoolSTX
- **Telegram**: t.me/wellnesspool
- **Website**: wellnesspool.health
- **Email**: health@wellnesspool.health

## Contributing

Help build the future of health incentives:

**Needed Skills**:
- Wearable API integration
- Healthcare compliance expertise
- Mobile development (React Native)
- Smart contract auditing
- Health data privacy

**Process**:
1. Join community channels
2. Review open issues
3. Submit proposals for discussion
4. Fork and implement features
5. Create PR with tests

## FAQ

**Q: Is my health data on-chain?**
A: No. Only deposit amounts and optional activity categories are stored. No personal health information, biometrics, or identifiable data is recorded on-chain.

**Q: How are deposits used?**
A: The protocol manager (typically a DAO) can withdraw deposits to return to verified participants, fund platform development, or distribute as community rewards.

**Q: Can I get my deposit back?**
A: That depends on the protocol manager's verification policies. Some implementations return deposits for verified activities, others use them as commitment mechanisms or treasury funds.

**Q: Are wellness credits worth anything?**
A: They're fungible tokens tradeable on DEXes. Value depends on utility (partner discounts, governance rights) and market demand.

**Q: What if I miss a week?**
A: Your consistency streak resets to 1, but all other stats remain. Simply start logging again to rebuild your streak.

**Q: How is elite status verified?**
A: Automatically checked on-chain. Once total deposits reach 21.6 STX (18x minimum), you can claim the bonus.

**Q: Can I log multiple activities per day?**
A: Yes! Each log creates a new activity record. Your totals and streaks accumulate accordingly.

**Q: Is this HIPAA compliant?**
A: The smart contract itself doesn't handle protected health information (PHI). However, integrators should ensure off-chain systems comply with relevant regulations.

## Legal Disclaimers

- WellnessPool is a financial incentive system, not medical advice
- Consult healthcare professionals before starting exercise programs
- Platform does not diagnose, treat, or prevent any medical conditions
- Token values can fluctuate; participate responsibly
- Verify local regulations regarding health data and financial incentives

## Research & Evidence

Behavioral economics research supports financial incentives for health:
- Meta-analysis: monetary incentives increase exercise adherence by 30-50%
- Commitment contracts reduce unhealthy behaviors by 35%
- Social accountability through transparency improves long-term outcomes
- Immediate rewards (vs delayed) have stronger behavioral impact

## License

MIT License - Open source for global health innovation

## Acknowledgments

**Inspired by**:
- Vitality health insurance rewards programs
- StepBet's fitness betting mechanics
- HealthyWage weight loss challenges
- The Stacks community's DeFi innovations

**Special Thanks**:
- Stacks Foundation for grant support
- Healthcare partners for integration guidance
- Community beta testers
- Behavioral economics researchers