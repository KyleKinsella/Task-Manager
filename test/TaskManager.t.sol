// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {TaskManager} from "../src/TaskManager.sol";

contract TaskManagerTest is Test {
    TaskManager public tm;
    address public alice;
    address public bob;

    function setUp() public {
        tm = new TaskManager();
        alice = makeAddr("Alice");
        bob = makeAddr("Bob");
    }

    function testInitConditions() public {
        uint256 tasksLenght = tm.getTaskLenght();
        assertEq(tasksLenght, 0);
    }

    function testSingleTask() public {
        // 1. pretend to be someone, kyle
        // 2. kyle adds a task to the task manager
        // 3. assert that there are now one task in the task manager

        vm.prank(alice); // for ONLY the next line, pretend to be alice 

        tm.addTask("wash the dishes", TaskManager.Status.Todo); 
        
        // no longer alice with the below:
        uint256 tasksLenght = tm.getTaskLenght();

        // tm.getMyTasks(); // dont do this, you are fooling yourself

        assertEq(tasksLenght, 1);


        // 4. alice tries to update the status of the task
        // 5. check that the status did update

        vm.prank(alice);
        tm.updateStatus(0, TaskManager.Status.Done); // 4
        
        (, TaskManager.Status updateStatus, ) = tm.getTask(0); // solidity can return multiple values

        assertTrue(updateStatus == TaskManager.Status.Done);
    }


    function testMultipleTasks() public {
        // pretend to be someone, kyle and add a task
        // pretend to be bob and create another task
        // pretend to be alice again and create a final task

        vm.prank(alice);
        tm.addTask("task #1", TaskManager.Status.Doing);

        vm.prank(bob);
        tm.addTask("task #2", TaskManager.Status.Canceled);

        vm.prank(alice);
        tm.addTask("task 3", TaskManager.Status.Todo);

        uint256 tasksLenght = tm.getTaskLenght();
        assertEq(tasksLenght, 3);


        // 5. assert that alice has 2 tasks 
        // 6. assert that bob has 1 task

        vm.prank(alice);
        uint256[] memory aliceTasks = tm.getMyTasks(); 

        vm.prank(bob);
        uint256[] memory bobTasks = tm.getMyTasks(); 

        assertEq(aliceTasks.length, 2);

        assertEq(bobTasks.length, 1);
        // assertEq(left, right);

    }

    function testBounty() public {
        vm.prank(alice);
        taskManager.addTask("foo");
        vm.prank(alice);

        taskManager.setWorker(0, bob);

        // deal 10 ether to carol //
        vm.deal(carol, 10 ether);

        uint256 carolBalance = carol.balance;
        assertEq(carolBalance, 10 ether);

        vm.prank(carol);

        // add a bountry to a task (#0) //
        bytes memory fnCall = abi.encodeWithSignature("addBounty(uint256)", 0);
        (bool okay, ) = address(taskManager).call{value: 1 ether}(fnCall);
        assertEq(okay, true);

        uint256 bobBalance = bob.balance;
        assertEq(bobBalance, 0);

        vm.prank(alice);

        taskManager.setDone(0);

        uint256 bobUpdatedBalance = bob.balance;
        assertEq(bobUpdatedBalance, 1 ether);
    }
}
