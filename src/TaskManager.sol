// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

error Unauthorised();

contract TaskManager {
    enum Status {
        Todo, // 0
        Doing, // 1
        Done // 2
        // Canceled // 3 --- dont need for final lab!!!
    }

    struct Task {
        string name;
        Status status;
        address owner;
        address worker;
        uint256 bounty;
    }

    // event TaskAdded(uint256 id, Task task); // only runs if something major happens

    Task[] public tasks;

    mapping(address => uint256[]) public tasksByOwner;

    event TaskAdded(uint256 id, string name, Status s, address owner);

    modifier onlyOwner(uint256 _taskId) {
        require(_taskId == 1, "id 1 can call this function");
        _;
    }

    function addTask(string calldata _name) public returns (uint256 index) {
        address worker = address(0);
        tasks.push(Task(_name, Status.Todo, msg.sender, worker, 0));
        tasksByOwner[msg.sender].push(tasks.length);

        // TaskManager public t;
        // TaskManager public tm;
        // TaskManager tm = new TaskManager();
        // TaskManager public t = tm.Task;

        // call event 
        emit TaskAdded(index, _name, Status.Todo, msg.sender);
        return index;
    }

    function updateStatus(uint256 _taskId, Status _status) public onlyOwner(_taskId) {
        require(_taskId < tasks.length, "Invalid task ID");
        Task storage task = tasks[_taskId];
        task.status = _status;
    }

    function getTask(uint256 _taskId) external view returns (string memory name, Status status, address owner) {
        Task storage task = tasks[_taskId]; 
        return (task.name, task.status, task.owner);
    }

    function getTaskLenght() public view returns (uint256) {
        return tasks.length;
    } 

    function getMyTasks() public view returns (uint256[] memory) {
        return tasksByOwner[msg.sender];
    }

    function setWorker(uint256 _taskId, address _worker) public onlyOwner(_taskId) {
        Status status = tasks[_taskId].status;
        if (status == Status.Todo) {
            tasks[_taskId].status = Status.Doing;
            tasks[_taskId].worker = _worker;
        } else if (status == Status.Doing) {
            // do nothing
        } else if (status == Status.Done) {
            // do nothing
        }
    }

    function setDone(uint256 _taskId) public onlyOwner(_taskId) {
        Status status = tasks[_taskId].status;
        if (status == Status.Todo) {
            // do nothing
        } else if (status == Status.Doing) {
            tasks[_taskId].status = Status.Done;
            // TODO: We need to do the payout here!
            // uint256 amount = addBounty(_taskId);

            uint256 amount = tasks[_taskId].bounty;
            payable(tasks[_taskId].worker).transfer(amount);

        } else if (status == Status.Done) {
            // do nothing
        }
    }

    // this func accept eth // 
    function addBounty(uint256 _taskId) payable public {
        uint256 amount = msg.value; // amount that was sent (wei)
        tasks[_taskId].bounty += amount;
    }
}