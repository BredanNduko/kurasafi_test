// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract TransparentVoting {
    struct Election {
        uint256 id;
        string name;
        uint256 startTime;
        uint256 endTime;
        address[] candidates;
        mapping(address => uint256) votes;
        uint256 totalVotes;
        bool isActive;
    }
    
    struct Voter {
        bool isRegistered;
        bool hasVoted;
        uint256 votedAt;
        bytes32 biometricHash;
        address soulboundToken;
    }
    
    mapping(uint256 => Election) public elections;
    mapping(address => Voter) public voters;
    mapping(bytes32 => bool) public usedVoteHashes;
    
    uint256 public electionCount;
    address public admin;
    
    event VoterRegistered(address indexed voter, bytes32 biometricHash);
    event VoteCast(uint256 indexed electionId, address indexed voter, bytes32 voteHash);
    event ElectionCreated(uint256 indexed electionId, string name, uint256 endTime);
    event AuditLog(string action, address indexed actor, uint256 timestamp);
    
    modifier onlyAdmin() { require(msg.sender == admin, "Only admin"); _; }
    modifier electionExists(uint256 _electionId) { require(_electionId < electionCount, "Election does not exist"); _; }
    modifier votingOpen(uint256 _electionId) {
        Election storage election = elections[_electionId];
        require(block.timestamp >= election.startTime, "Voting not started");
        require(block.timestamp <= election.endTime, "Voting ended");
        _;
    }
    
    constructor() { admin = msg.sender; emit AuditLog("Contract deployed", admin, block.timestamp); }
    
    function registerVoter(bytes32 _biometricHash) external {
        require(!voters[msg.sender].isRegistered, "Already registered");
        require(_biometricHash != bytes32(0), "Invalid biometric hash");
        voters[msg.sender] = Voter({ isRegistered: true, hasVoted: false, votedAt: 0, biometricHash: _biometricHash, soulboundToken: address(0) });
        emit VoterRegistered(msg.sender, _biometricHash);
        emit AuditLog("Voter registered", msg.sender, block.timestamp);
    }
    
    function createElection(string memory _name, uint256 _startTime, uint256 _endTime, address[] memory _candidates) external onlyAdmin returns (uint256) {
        require(_endTime > _startTime, "Invalid time range");
        require(_candidates.length > 0, "At least one candidate");
        uint256 electionId = electionCount++;
        Election storage newElection = elections[electionId];
        newElection.id = electionId;
        newElection.name = _name;
        newElection.startTime = _startTime;
        newElection.endTime = _endTime;
        newElection.isActive = true;
        for (uint i = 0; i < _candidates.length; i++) newElection.candidates.push(_candidates[i]);
        emit ElectionCreated(electionId, _name, _endTime);
        emit AuditLog("Election created", admin, block.timestamp);
        return electionId;
    }
    
    function castVote(uint256 _electionId, address _candidate, bytes32 _voteHash, bytes32 _zkProof) external electionExists(_electionId) votingOpen(_electionId) {
        Voter storage voter = voters[msg.sender];
        Election storage election = elections[_electionId];
        require(voter.isRegistered, "Not registered");
        require(!voter.hasVoted, "Already voted");
        require(!usedVoteHashes[_voteHash], "Duplicate vote hash");
        bool candidateExists = false;
        for (uint i = 0; i < election.candidates.length; i++) { if (election.candidates[i] == _candidate) { candidateExists = true; break; } }
        require(candidateExists, "Invalid candidate");
        election.votes[_candidate]++;
        election.totalVotes++;
        voter.hasVoted = true;
        voter.votedAt = block.timestamp;
        usedVoteHashes[_voteHash] = true;
        emit VoteCast(_electionId, msg.sender, _voteHash);
        emit AuditLog("Vote cast", msg.sender, block.timestamp);
    }
    
    function getResults(uint256 _electionId) external view electionExists(_electionId) returns (uint256 totalVotes, address[] memory candidates, uint256[] memory voteCounts) {
        Election storage election = elections[_electionId];
        totalVotes = election.totalVotes;
        candidates = election.candidates;
        voteCounts = new uint256[](candidates.length);
        for (uint i = 0; i < candidates.length; i++) voteCounts[i] = election.votes[candidates[i]];
        return (totalVotes, candidates, voteCounts);
    }
    
    function verifyVote(bytes32 _voteHash) external view returns (bool) { return usedVoteHashes[_voteHash]; }
    
    function getVoterStatus(address _voter) external view returns (bool isRegistered, bool hasVoted, uint256 votedAt) {
        Voter storage voter = voters[_voter];
        return (voter.isRegistered, voter.hasVoted, voter.votedAt);
    }
}