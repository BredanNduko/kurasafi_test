// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

contract SoulboundNFT is ERC721, Ownable {
    using Counters for Counters.Counter;
    Counters.Counter private _tokenIdCounter;
    
    mapping(address => bool) public hasMinted;
    mapping(uint256 => address) public voterOfToken;
    mapping(uint256 => bytes32) public biometricHashOfToken;
    
    event SoulboundMinted(address indexed voter, uint256 tokenId, bytes32 biometricHash);
    
    constructor() ERC721("SoulboundVoterNFT", "sVOTE") {}
    
    function mintSoulbound(address _voter, bytes32 _biometricHash) external onlyOwner {
        require(!hasMinted[_voter], "Already has soulbound token");
        uint256 tokenId = _tokenIdCounter.current();
        _tokenIdCounter.increment();
        _safeMint(_voter, tokenId);
        hasMinted[_voter] = true;
        voterOfToken[tokenId] = _voter;
        biometricHashOfToken[tokenId] = _biometricHash;
        emit SoulboundMinted(_voter, tokenId, _biometricHash);
    }
    
    function transferFrom(address, address, uint256) public pure override { revert("Soulbound: Non-transferable"); }
    function safeTransferFrom(address, address, uint256) public pure override { revert("Soulbound: Non-transferable"); }
    function safeTransferFrom(address, address, uint256, bytes memory) public pure override { revert("Soulbound: Non-transferable"); }
    function approve(address, uint256) public pure override { revert("Soulbound: Non-transferable"); }
    function setApprovalForAll(address, bool) public pure override { revert("Soulbound: Non-transferable"); }
    
    function getVoterByToken(uint256 _tokenId) external view returns (address) { return voterOfToken[_tokenId]; }
    function getBiometricHash(uint256 _tokenId) external view returns (bytes32) { return biometricHashOfToken[_tokenId]; }
    function hasVoterMinted(address _voter) external view returns (bool) { return hasMinted[_voter]; }
}