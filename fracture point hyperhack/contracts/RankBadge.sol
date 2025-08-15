// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24; // Updated pragma to match your current code

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "hardhat/console.sol";

contract RankBadge is ERC721URIStorage, Ownable {
  
    address public claimManagerContract;

    event ClaimManagerSet(address newClaimManager);

    modifier onlyClaimManager() {
        require(msg.sender == claimManagerContract, "RankBadge: Not authorized (ClaimManager only)");
        _;
    }

    function setClaimManagerContract(address _claimManager) public onlyOwner {
        require(_claimManager != address(0), "RankBadge: ClaimManager cannot be zero address");
        claimManagerContract = _claimManager;
        emit ClaimManagerSet(_claimManager);
        console.log("RankBadge: ClaimManager contract set to:", _claimManager);
    }

  
    uint256 private _tokenIds; 

    constructor()
        ERC721("Fracture Point Rank Badge", "FPRB")
        Ownable(msg.sender)
    {
    }

    
    function mintBadge(address player, uint256 tokenId, string memory metadataURI) public onlyClaimManager returns (uint256) {
        _mint(player, tokenId);
        _setTokenURI(tokenId, metadataURI);
    

        console.log("RankBadge: Minted badge ID %s to %s with URI %s", tokenId, player, metadataURI);
        return tokenId;
    }
}