// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SecureVotingSystem {
    struct Candidate {
        uint256 id;
        string name;
        uint256 voteCount;
    }

    address public immutable chairman;
    bool public votingActive;
    uint256 public totalVotes;
    uint256 public constant MAX_CANDIDATES = 100;

    Candidate[] private candidates;
    mapping(address => bool) public hasVoted;
    mapping(address => uint256) public voterChoice;

    uint256 private currentWinnerId;
    bool private hasWinner;

    event CandidateAdded(uint256 indexed candidateId, string name);
    event Voted(address indexed voter, uint256 indexed candidateId);
    event VotingStarted();
    event VotingEnded();

    modifier onlyChairman() {
        require(msg.sender == chairman, "Only chairman can do this");
        _;
    }

    modifier votingIsActive() {
        require(votingActive, "Voting is not active");
        _;
    }

    constructor() {
        chairman = msg.sender;
        votingActive = true;
    }

    function addCandidate(string memory name) external onlyChairman votingIsActive {
        require(bytes(name).length > 0, "Candidate name is required");
        require(candidates.length < MAX_CANDIDATES, "Candidate limit reached");

        uint256 candidateId = candidates.length;
        candidates.push(Candidate(candidateId, name, 0));

        emit CandidateAdded(candidateId, name);
    }

    function vote(uint256 candidateId) external votingIsActive {
        require(!hasVoted[msg.sender], "You have already voted");
        require(candidateId < candidates.length, "Invalid candidate");

        hasVoted[msg.sender] = true;
        voterChoice[msg.sender] = candidateId;

        Candidate storage selectedCandidate = candidates[candidateId];
        selectedCandidate.voteCount++;
        totalVotes++;

        if (!hasWinner || selectedCandidate.voteCount > candidates[currentWinnerId].voteCount) {
            currentWinnerId = candidateId;
            hasWinner = true;
        }

        emit Voted(msg.sender, candidateId);
    }

    function endVoting() external onlyChairman {
        require(votingActive, "Voting already ended");

        votingActive = false;

        emit VotingEnded();
    }

    function startVoting() external onlyChairman {
        require(!votingActive, "Voting already active");

        votingActive = true;

        emit VotingStarted();
    }

    function getCandidatesCount() external view returns (uint256) {
        return candidates.length;
    }

    function getCandidate(uint256 candidateId)
        external
        view
        returns (uint256 id, string memory name, uint256 voteCount)
    {
        require(candidateId < candidates.length, "Invalid candidate");

        Candidate memory candidate = candidates[candidateId];
        return (candidate.id, candidate.name, candidate.voteCount);
    }

    function getWinner()
        external
        view
        returns (uint256 winnerId, string memory winnerName, uint256 winnerVotes)
    {
        require(!votingActive, "Voting still active");
        require(candidates.length > 0, "No candidates");
        require(hasWinner, "No votes yet");

        Candidate memory winner = candidates[currentWinnerId];
        return (winner.id, winner.name, winner.voteCount);
    }
}
