// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Simple Escrow
 * @notice Payer deposits ETH, and only the designated receiver can withdraw when released.
 * The escrow agent (payer) can cancel and reclaim funds before release.
 */
contract SimpleEscrow {
    address public payer;
    address public receiver;
    bool public isFunded;
    bool public isReleased;
    bool public initialized;

    modifier onlyPayer() {
        require(msg.sender == payer, "Not payer");
        _;
    }

    modifier onlyReceiver() {
        require(msg.sender == receiver, "Not receiver");
        _;
    }

    modifier escrowFunded() {
        require(isFunded, "Escrow not funded");
        _;
    }

    /**
     * @notice Initialize the escrow contract
     * @param _receiver Address of the receiver who will receive payment
     */
    function initialize(address _receiver) external {
        require(!initialized, "Already initialized");
        require(_receiver != address(0), "Invalid receiver");

        payer = msg.sender;
        receiver = _receiver;
        initialized = true;
    }

    /**
     * @notice Fund the escrow. Only callable by payer. Can only fund once.
     */
    function fund() external payable onlyPayer {
        require(!isFunded, "Already funded");
        require(msg.value > 0, "Must send ETH");

        isFunded = true;
    }

    /**
     * @notice Release funds to the receiver. Only callable by payer.
     */
    function release() external onlyPayer escrowFunded {
        require(!isReleased, "Already released");

        isReleased = true;
        payable(receiver).transfer(address(this).balance);
    }

    /**
     * @notice Cancel the escrow and return funds to the payer. Only before release.
     */
    function cancel() external onlyPayer escrowFunded {
        require(!isReleased, "Already released");

        isFunded = false;
        payable(payer).transfer(address(this).balance);
    }

    /**
     * @notice Check contract balance
     */
    function getBalance() external view returns (uint) {
        return address(this).balance;
    }

    receive() external payable {}
}
