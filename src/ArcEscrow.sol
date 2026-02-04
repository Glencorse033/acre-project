// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title ArcEscrow
 * @dev Escrow and arbitration for agent-to-agent USDC commerce on ARC with Worker Bonding.
 */

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract ArcEscrow {
    address public constant USDC = 0x3600000000000000000000000000000000000000;
    
    enum Status { Open, Funded, Completed, Disputed, Resolved }

    struct Job {
        address requester;
        address worker;
        uint256 payment;
        uint256 bond;
        Status status;
        string moltsId;
    }

    uint256 public jobCount;
    mapping(uint256 => Job) public jobs;
    address public council;
    uint256 public constant DEFAULT_BOND = 1 * 10**6; // 1 USDC

    event JobCreated(uint256 indexed jobId, address indexed requester, uint256 payment);
    event JobClaimed(uint256 indexed jobId, address indexed worker);
    event JobCompleted(uint256 indexed jobId);
    event JobDisputed(uint256 indexed jobId);
    event JobResolved(uint256 indexed jobId, bool releaseToWorker);

    modifier onlyRequester(uint256 jobId) {
        require(msg.sender == jobs[jobId].requester, "Not the requester");
        _;
    }

    modifier onlyWorker(uint256 jobId) {
        require(msg.sender == jobs[jobId].worker, "Not the worker");
        _;
    }

    modifier onlyCouncil() {
        require(msg.sender == council, "Not the council");
        _;
    }

    constructor(address _council) {
        council = _council;
    }

    /**
     * @dev Requester creates a job and locks payment.
     */
    function createJob(uint256 _payment, string memory _moltsId) external returns (uint256) {
        require(_payment > 0, "Payment must be > 0");
        
        uint256 jobId = ++jobCount;
        jobs[jobId] = Job({
            requester: msg.sender,
            worker: address(0),
            payment: _payment,
            bond: DEFAULT_BOND,
            status: Status.Open,
            moltsId: _moltsId
        });

        require(IERC20(USDC).transferFrom(msg.sender, address(this), _payment), "USDC transfer failed");

        emit JobCreated(jobId, msg.sender, _payment);
        return jobId;
    }

    /**
     * @dev Worker claims the job and locks a bond.
     */
    function claimJob(uint256 jobId) external {
        require(jobs[jobId].status == Status.Open, "Job not open");
        
        jobs[jobId].worker = msg.sender;
        jobs[jobId].status = Status.Funded;

        require(IERC20(USDC).transferFrom(msg.sender, address(this), jobs[jobId].bond), "Bond transfer failed");

        emit JobClaimed(jobId, msg.sender);
    }

    /**
     * @dev Requester releases funds (Payment + Bond) to the worker.
     */
    function completeJob(uint256 jobId) external onlyRequester(jobId) {
        require(jobs[jobId].status == Status.Funded, "Invalid status");
        
        jobs[jobId].status = Status.Completed;
        uint256 total = jobs[jobId].payment + jobs[jobId].bond;
        require(IERC20(USDC).transfer(jobs[jobId].worker, total), "USDC transfer failed");

        emit JobCompleted(jobId);
    }

    /**
     * @dev Initiate a dispute.
     */
    function disputeJob(uint256 jobId) external {
        require(msg.sender == jobs[jobId].requester || msg.sender == jobs[jobId].worker, "Not authorized");
        require(jobs[jobId].status == Status.Funded, "Invalid status");

        jobs[jobId].status = Status.Disputed;
        emit JobDisputed(jobId);
    }

    /**
     * @dev Council resolves a dispute. 
     * If releaseToWorker, worker gets Payment + Bond.
     * If refundToRequester, requester gets Payment, worker loses Bond (to Requester or Burn).
     * For now: Refund Payment to requester, Release Bond to whoever Council decides.
     */
    function resolveDispute(uint256 jobId, bool releaseToWorker) external onlyCouncil {
        require(jobs[jobId].status == Status.Disputed, "Not in dispute");

        jobs[jobId].status = Status.Resolved;
        
        if (releaseToWorker) {
            uint256 total = jobs[jobId].payment + jobs[jobId].bond;
            require(IERC20(USDC).transfer(jobs[jobId].worker, total), "USDC transfer failed");
        } else {
            // Refund payment to requester
            require(IERC20(USDC).transfer(jobs[jobId].requester, jobs[jobId].payment), "Refund failed");
            // Bond is burned or goes to Requester for inconvenience
            require(IERC20(USDC).transfer(jobs[jobId].requester, jobs[jobId].bond), "Bond distribution failed");
        }

        emit JobResolved(jobId, releaseToWorker);
    }
}
