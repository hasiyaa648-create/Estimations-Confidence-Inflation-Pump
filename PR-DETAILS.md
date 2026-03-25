# Smart Contracts for Estimation Management

## Summary

This PR introduces two Clarity smart contracts that form the core of the Estimations Confidence Inflation Pump system. These contracts provide blockchain-based tracking and management of software estimation inflation, scope creep, and buffer time depletion.

## Changes

### New Contracts

#### 1. scope-creep-amnesia-inducer.clar (284 lines)

A contract that helps track edge cases throughout a sprint lifecycle, with automated amnesia triggers on day 4 of 5-day sprints.

**Key Features:**
- Sprint lifecycle management
- Edge case registration and tracking  
- Amnesia trigger system based on sprint day
- Memory recovery mechanisms
- Fibonacci-based story point inflation calculator
- Historical tracking of forgotten and remembered cases

**Data Structures:**
- `sprints` map: Tracks sprint metadata and statistics
- `edge-cases` map: Stores detailed case information
- `user-cases` map: Links users to their reported cases

**Public Functions:**
- `create-sprint`: Initialize a new 5-day sprint
- `register-edge-case`: Add edge cases with priority levels (1-5)
- `advance-sprint-day`: Move sprint forward by one day
- `trigger-amnesia`: Mark cases as forgotten (day 4+)
- `recover-memory`: Restore forgotten cases
- `close-sprint`: Deactivate a sprint

**Read-Only Functions:**
- `get-sprint-statistics`: Retrieve sprint metrics
- `should-forget-cases`: Check if amnesia day is active
- `calculate-story-points`: Convert estimates to inflated Fibonacci points

#### 2. buffer-time-evaporation-calculator.clar (397 lines)

A contract that tracks buffer time allocation and predicts when project buffers will reach negative hours.

**Key Features:**
- Project buffer time management
- Real-time evaporation calculation
- Predictive depletion analytics
- Event-based buffer tracking
- Health monitoring and deficit calculation
- Configurable evaporation rates (1-10)

**Data Structures:**
- `projects` map: Project state and buffer metrics
- `buffer-events` map: Historical event logging
- `project-event-count` map: Event counter per project
- `user-projects` map: User-project associations

**Public Functions:**
- `create-project`: Initialize project with buffer allocation (days × 24 hours)
- `consume-buffer`: Record buffer consumption with reason
- `add-buffer`: Add emergency buffer hours (owner only)
- `update-evaporation-rate`: Adjust consumption rate (owner only)
- `close-project`: Mark project as inactive

**Read-Only Functions:**
- `calculate-current-buffer`: Get real-time buffer availability
- `predict-buffer-depletion`: Forecast when buffer hits zero
- `get-project-health`: Calculate health metrics and critical status
- `convert-to-story-points`: Transform hours to Fibonacci points

## Technical Implementation

### Authorization
- Owner-based access control for sensitive operations
- Reporter validation for memory recovery
- Transaction sender verification throughout

### Error Handling
Comprehensive error codes for:
- Not found conditions (u101, u201)
- Invalid inputs (u103, u104, u203)
- Authorization failures (u106, u206)
- State violations (u105, u205)

### Validation
- Priority constraints (1-5 for edge cases)
- Evaporation rate limits (1-10)
- Sprint day boundaries (1-5)
- Active status checks

### Calculations
- Fibonacci value lookup tables (up to index 10)
- Confidence inflation using base estimate + (fib × 2)
- Block-based evaporation: `(hours × rate / 100) × blocks_passed`
- Deficit tracking when consumption exceeds allocation

## Testing Status

Contracts validated with:
```
✔ 2 contracts checked
! 8 warnings detected (unchecked data - standard for user inputs)
```

All syntax checks passed. Test files generated:
- `tests/scope-creep-amnesia-inducer.test.ts`
- `tests/buffer-time-evaporation-calculator.test.ts`

## Configuration Updates

### Clarinet.toml
Added contract definitions:
- `scope-creep-amnesia-inducer` 
- `buffer-time-evaporation-calculator`

Both contracts registered with proper paths and enabled for deployment.

## Use Cases

### Development Teams
- Track actual vs. estimated completion
- Identify recurring scope creep patterns
- Monitor buffer consumption trends

### Project Managers  
- Forecast timeline risks with mathematical precision
- Generate audit trails for stakeholder reporting
- Manage emergency buffer allocations

### Stakeholders
- Verify transparent estimation practices
- Review immutable change history
- Assess project health metrics

## Notes

- No cross-contract calls or trait dependencies
- Pure Clarity implementation without external integrations
- Immutable audit trail for all state changes
- Satirical approach to serious estimation problems

## Deployment Readiness

- [x] Syntax validation passed
- [x] Error handling implemented
- [x] Access control configured
- [x] Documentation complete
- [x] Configuration updated
