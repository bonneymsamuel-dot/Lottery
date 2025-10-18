// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title SimpleLottery
 * @dev A basic lottery smart contract where users can enter by paying Ether.
 * The manager can then pick a random winner who receives the total pot.
 */
contract SimpleLottery {
    address public manager;
    address payable[] public players;

    constructor() {
        manager = msg.sender; // deployer becomes manager
    }

    /// @notice Enter the lottery by sending Ether (minimum 0.01 ETH)
    function enter() public payable {
        require(msg.value >= 0.01 ether, "Minimum entry is 0.01 ETH");
        players.push(payable(msg.sender));
    }

    /// @notice Return all players
    function getPlayers() public view returns (address payable[] memory) {
        return players;
    }

    /// @notice Get total lottery balance
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /// @notice Pick a random winner (only manager can do this)
    function pickWinner() public onlyManager {
        require(players.length > 0, "No players entered yet");

        uint256 index = random() % players.length;
        address payable winner = players[index];

        // Transfer the entire balance to the winner
        winner.transfer(address(this).balance);

        // Reset for next round
        delete players;
    }

    /// @dev Generate a pseudo-random number (not secure for production)
    function random() private view returns (uint256) {
        return
            uint256(
                keccak256(
                    abi.encodePacked(block.timestamp, block.prevrandao, players)
                )
            );
    }

    /// @dev Restrict functions to manager only
    modifier onlyManager() {
        require(msg.sender == manager, "Only manager can call this");
        _;
    }
}
