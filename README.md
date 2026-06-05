# Secure Electronic Voting System

This project is a secure Solidity voting smart contract designed to be tested directly in Remix IDE.

The contract lets a chairman add candidates, lets each wallet vote once, prevents invalid votes, emits events for important actions, and tracks the winner efficiently while voting happens.

## Features

- Chairman-only administration using an `onlyChairman` modifier.
- One vote per address using the `hasVoted` mapping.
- Candidate validation before every vote.
- Voting start and end controls.
- Event logs for candidates, votes, and voting status changes.
- Maximum candidate limit to reduce denial-of-service risk.
- Winner tracking during voting to avoid looping through all candidates later.

## Contract

Main file:

```text
contracts/SecureVotingSystem.sol
```

Solidity version:

```solidity
pragma solidity ^0.8.19;
```

## How to Run in Remix

1. Open [Remix IDE](https://remix.ethereum.org/).
2. Create a new file named `SecureVotingSystem.sol`.
3. Copy the code from `contracts/SecureVotingSystem.sol` into Remix.
4. Go to the **Solidity Compiler** tab.
5. Select compiler version `0.8.19` or any compatible `0.8.x` version.
6. Click **Compile SecureVotingSystem.sol**.
7. Go to the **Deploy & Run Transactions** tab.
8. Set the environment to **Remix VM**.
9. Deploy the `SecureVotingSystem` contract.

The account that deploys the contract becomes the `chairman`.

## Remix Test Scenario

### 1. Add Candidates

Use the deployer account and call:

```text
addCandidate("Alice")
addCandidate("Bob")
addCandidate("Charlie")
```

Then call:

```text
getCandidatesCount()
```

Expected result:

```text
3
```

### 2. Vote

Switch to another Remix account and vote for candidate `0`:

```text
vote(0)
```

Check the candidate:

```text
getCandidate(0)
```

Expected result:

```text
0, Alice, 1
```

### 3. Prevent Double Voting

From the same account, call again:

```text
vote(1)
```

Expected result:

```text
Transaction reverted: You have already voted
```

### 4. Vote From Another Account

Switch to a different Remix account and call:

```text
vote(1)
```

Then check:

```text
getCandidate(1)
```

Expected result:

```text
1, Bob, 1
```

### 5. Test Invalid Candidate

Call:

```text
vote(99)
```

Expected result:

```text
Transaction reverted: Invalid candidate
```

### 6. End Voting

Switch back to the chairman account and call:

```text
endVoting()
```

Then call:

```text
getWinner()
```

Expected result example:

```text
0, Alice, 1
```

If Alice and Bob both have one vote, Alice remains the winner because she reached the highest vote count first.

### 7. Prevent Voting After End

After `endVoting()`, try:

```text
vote(2)
```

Expected result:

```text
Transaction reverted: Voting is not active
```

## Function Reference

### `addCandidate(string name)`

Adds a new candidate.

Requirements:

- Caller must be the chairman.
- Voting must be active.
- Candidate name cannot be empty.
- Candidate count must be below `MAX_CANDIDATES`.

### `vote(uint256 candidateId)`

Votes for a candidate.

Requirements:

- Voting must be active.
- Caller must not have voted before.
- Candidate ID must exist.

### `endVoting()`

Ends the voting session.

Requirements:

- Caller must be the chairman.
- Voting must currently be active.

### `startVoting()`

Starts voting again after it has been ended.

Requirements:

- Caller must be the chairman.
- Voting must currently be inactive.

Note: Restarting voting does not reset old votes. It only reopens the same election.

### `getCandidate(uint256 candidateId)`

Returns:

```text
id, name, voteCount
```

### `getWinner()`

Returns:

```text
winnerId, winnerName, winnerVotes
```

Requirements:

- Voting must be ended.
- At least one candidate must exist.
- At least one vote must have been cast.

## Security Notes

### Access Control

Only the chairman can add candidates and control voting status. This protects critical administrative actions.

### Input Validation

The contract uses `require()` to reject invalid candidates, empty names, repeated votes, and unauthorized calls.

### Double Voting Protection

Each voter address is stored in `hasVoted`. Once an address votes, it cannot vote again.

### Checks-Effects-Interactions Pattern

The `vote()` function validates inputs first, updates contract state second, and emits an event last. There are no external calls, so reentrancy risk is minimal.

### Denial-of-Service Protection

The contract limits candidates to `MAX_CANDIDATES = 100` and tracks the current winner during voting. This avoids relying on an expensive loop to find the winner after voting ends.

### Front-Running

This simple version does not hide votes before confirmation. A more advanced version could use a commit-reveal voting scheme.

## Example Accounts in Remix

- Account 1: deploys the contract and becomes chairman.
- Account 1: adds candidates.
- Account 2: votes for Alice.
- Account 3: votes for Bob.
- Account 1: ends voting.
- Anyone: reads the winner.
