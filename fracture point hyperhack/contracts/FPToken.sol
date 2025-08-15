// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "hardhat/console.sol";

contract FPToken is ERC20, Ownable {
    address public alithOracle;

    address public claimManagerContract;

    event AlithSet(address newAlith);
    event ClaimManagerSet(address newClaimManager);
    event RiftXPDistributed(address winner, address firstExtraction, address secondExtraction);
    event XPBurned(address player, uint256 amount);

    modifier onlyAlith() {
        require(msg.sender == alithOracle, "FPToken: Not authorized (Alith only)");
        _;
    }

    modifier onlyAlithOrClaimManager() {
        require(msg.sender == alithOracle || msg.sender == claimManagerContract, "FPToken: Not authorized (Alith or ClaimManager only)");
        _;
    }

    constructor(address initialOwner, address _alithOracle)
        ERC20("FuturePoint Token", "FPXP")
        Ownable(initialOwner)
    {
        require(_alithOracle != address(0), "FPToken: Alith oracle cannot be zero address");
        alithOracle = _alithOracle;
        emit AlithSet(_alithOracle);
        console.log("FPToken: Constructor called. Alith Oracle set to:", _alithOracle);
    }
 
    function setClaimManagerContract(address _claimManager) public onlyOwner {
        require(_claimManager != address(0), "FPToken: ClaimManager cannot be zero address");
        claimManagerContract = _claimManager;
        emit ClaimManagerSet(_claimManager);
        console.log("FPToken: ClaimManager contract set to:", _claimManager);
    }

    function distributeRiftXP(
        address _winner,
        address _firstExtraction,
        address _secondExtraction
    ) public {
        _mint(_winner, 50 ether);
        _mint(_firstExtraction, 30 ether);
        _mint(_secondExtraction, 20 ether);
        emit RiftXPDistributed(_winner, _firstExtraction, _secondExtraction);
        console.log("FPToken: XP minted for Rift.");
    }

    function setAlithOracle(address newAlith) external onlyOwner {
        require(newAlith != address(0), "FPToken: Alith oracle cannot be zero address");
        alithOracle = newAlith;
        emit AlithSet(newAlith);
    }

    function publicMint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    function burnSeasonXP(address _player, uint256 _amount) public onlyAlithOrClaimManager {
        require(balanceOf(_player) >= _amount, "FPToken: Insufficient XP");
        _burn(_player, _amount);
        emit XPBurned(_player, _amount);
        console.log("FPToken: burnSeasonXP called by %s for player: %s amount: %s", msg.sender, _player, _amount);
    }

    function _update(address from, address to, uint256 value) internal override {
        if (from != address(0) && to != address(0)) {
            require(msg.sender == alithOracle || msg.sender == claimManagerContract, "FPToken: Transfers disabled (except for burning)");
        }
        super._update(from, to, value);
    }
}