// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

//  @title UrbanMoveTaxi
//  @notice Prototype smart contract for UrbanMove Taxi Services (Ireland).
// @dev Automates taxi booking, fare escrow, ride lifecycle tracking,and payment release between a passenger and a licensed driver.
 
contract UrbanMoveTaxi {
    enum RideState {
        Available,
        Booked,
        InProgress,
        Completed,
        Cancelled
    }

    address public immutable driver;
    address public passenger;
    uint256 public immutable fareAmount;
    uint256 public escrowBalance;

    string public pickupLocation;
    string public dropoffLocation;
    uint256 public bookingTimestamp;
    uint256 public completionTimestamp;
    RideState public rideState;

    event RideBooked(
        address indexed passenger,
        address indexed driver,
        uint256 fareWei,
        string pickup,
        string dropoff,
        uint256 timestamp
    );
    event RideStarted(
        address indexed driver,
        address indexed passenger,
        uint256 timestamp
    );
    event PaymentReleased(
        address indexed passenger,
        address indexed driver,
        uint256 amountWei,
        uint256 timestamp
    );
    event RideCancelled(
        address indexed cancelledBy,
        address indexed refundedTo,
        uint256 refundWei,
        uint256 timestamp
    );
    event TaxiReset(
        address indexed driver,
        uint256 timestamp
    );

    modifier onlyDriver() {
        require(msg.sender == driver, "Only the taxi driver can call this");
        _;
    }

    modifier onlyPassenger() {
        require(msg.sender == passenger, "Only the booked passenger can call this");
        _;
    }

    constructor(uint256 _fareInEther) {
        require(_fareInEther > 0, "Fare must be greater than zero");
        driver = msg.sender;
        fareAmount = _fareInEther * 1 ether;
        rideState = RideState.Available;
    }

    function bookRide(string calldata _pickup, string calldata _dropoff) external payable {
        require(rideState == RideState.Available, "Taxi is not available");
        require(msg.sender != driver, "Driver cannot book own taxi");
        require(msg.value == fareAmount, "Send exact fare amount in Ether");
        require(bytes(_pickup).length > 0 && bytes(_dropoff).length > 0, "Pickup and dropoff required");

        passenger = msg.sender;
        pickupLocation = _pickup;
        dropoffLocation = _dropoff;
        escrowBalance = msg.value;
        bookingTimestamp = block.timestamp;
        completionTimestamp = 0;
        rideState = RideState.Booked;

        emit RideBooked(passenger, driver, msg.value, _pickup, _dropoff, block.timestamp);
    }

    function startRide() external onlyDriver {
        require(rideState == RideState.Booked, "Ride must be booked first");
        rideState = RideState.InProgress;

        emit RideStarted(driver, passenger, block.timestamp);
    }

    function completeRideAndPay() external onlyPassenger {
        require(rideState == RideState.InProgress, "Ride is not in progress");
        require(escrowBalance == fareAmount, "Escrow balance mismatch");

        uint256 payout = escrowBalance;
        escrowBalance = 0;
        rideState = RideState.Completed;
        completionTimestamp = block.timestamp;

        (bool ok, ) = payable(driver).call{value: payout}("");
        require(ok, "Fare payment transfer failed");

        emit PaymentReleased(passenger, driver, payout, block.timestamp);
    }

    function cancelBooking() external {
        require(rideState == RideState.Booked, "Can only cancel before ride starts");
        require(msg.sender == passenger || msg.sender == driver, "Only passenger or driver can cancel");

        address refundTo = passenger;
        uint256 refundAmount = escrowBalance;
        escrowBalance = 0;
        rideState = RideState.Cancelled;

        (bool ok, ) = payable(refundTo).call{value: refundAmount}("");
        require(ok, "Refund transfer failed");

        emit RideCancelled(msg.sender, refundTo, refundAmount, block.timestamp);
    }

    function resetTaxi() external onlyDriver {
        require(
            rideState == RideState.Completed || rideState == RideState.Cancelled,
            "Active ride cannot be reset"
        );

        passenger = address(0);
        pickupLocation = "";
        dropoffLocation = "";
        bookingTimestamp = 0;
        completionTimestamp = 0;
        rideState = RideState.Available;

        emit TaxiReset(driver, block.timestamp);
    }

    function getRideStatus() public view returns (string memory) {
        if (rideState == RideState.Available) return "Available";
        if (rideState == RideState.Booked) return "Booked";
        if (rideState == RideState.InProgress) return "InProgress";
        if (rideState == RideState.Completed) return "Completed";
        return "Cancelled";
    }

    function getRideSummary()
        external
        view
        returns (
            address _driver,
            address _passenger,
            uint256 _fareWei,
            uint256 _escrowWei,
            string memory _pickup,
            string memory _dropoff,
            string memory _status
        )
    {
        return (
            driver,
            passenger,
            fareAmount,
            escrowBalance,
            pickupLocation,
            dropoffLocation,
            getRideStatus()
        );
    }
}