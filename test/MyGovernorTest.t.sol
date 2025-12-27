//SPDX-License-Identifier:MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {MyGovernor} from "src/MyGovernor.sol";
import {Box} from "src/Box.sol";
import {TimeLock} from "src/TimeLock.sol";
import {MyGovToken} from "src/GovernanceToken.sol";

contract MyGovernorTest is Test {
    MyGovernor governor;
    Box box;
    TimeLock timelock;
    MyGovToken govToken;
    address public user = makeAddr("user");
    uint256 public constant INITIAL_SUPPLY = 100 ether;
    uint256 public constant MIN_DELAY = 3600; // An Hour after the vote passes
    // uint256 public constant VOTING_DELAY = 1; //How many blocks till a vote is active
    uint256 public constant VOTING_PERIOD=50400;
    address[] proposers;
    address[] executors;
    uint256[] values;
    bytes[] calldatas;
    address[] targets;

    function setUp() public {
        govToken = new MyGovToken();
        govToken.mint(user, INITIAL_SUPPLY);
        vm.startPrank(user);
        govToken.delegate(user);
        timelock = new TimeLock(MIN_DELAY, proposers, executors); //Anyone can propose and execute
        governor = new MyGovernor(govToken, timelock);
        bytes32 proposerRole = timelock.PROPOSER_ROLE();
        bytes32 executorRole = timelock.EXECUTOR_ROLE();
        bytes32 adminRole = timelock.DEFAULT_ADMIN_ROLE();
        timelock.grantRole(proposerRole, address(governor));
        timelock.grantRole(executorRole, address(0));
        timelock.revokeRole(adminRole, user);
        vm.stopPrank();

        box = new Box();
        box.transferOwnership(address(timelock));
    }

    function testCantUpdateBoxWithoutGovernance() public {
        vm.expectRevert();
        box.store(11);
    }

    function testGovernanceUpdatesBox() public {
        console.log("Box Number: ",box.getNumber());
        uint256 valueToStore = 121;
        string memory description = "Store 121 in Box";
        bytes memory encodedFunctionCall = abi.encodeWithSignature(
            "store(uint256)",
            valueToStore
        );
        values.push(0);
        calldatas.push(encodedFunctionCall);
        targets.push(address(box));
        //1 Propose to the DAO
        uint256 proposalId = governor.propose(
            targets,
            values,
            calldatas,
            description
        );
        //View the state
        console.log("Proposal State: ", uint256(governor.state(proposalId)));

        vm.warp(block.timestamp + governor.votingDelay() + 1);
        vm.roll(block.number + governor.votingDelay() + 1);
        console.log("Proposal State: ", uint256(governor.state(proposalId)));

        //2. Vote
        string memory reason = "Because Math is Hard!";
        uint8 voteWay=1; //voting for/yes
        vm.prank(user);
        governor.castVoteWithReason(proposalId,voteWay, reason);
        vm.warp(block.timestamp + VOTING_PERIOD + 1);
        vm.roll(block.number + VOTING_PERIOD + 1);

        //3. Queue the Txn
        bytes32 descriptionHash = keccak256(abi.encodePacked(description));
        governor.queue(targets,values,calldatas,descriptionHash);

        //4. execute
        vm.warp(block.timestamp + MIN_DELAY + 1);
        vm.roll(block.number + MIN_DELAY + 1);
        governor.execute(targets, values, calldatas, descriptionHash);
        console.log("Box Number: ",box.getNumber());
        assertEq(box.getNumber(),valueToStore);
    }
}
