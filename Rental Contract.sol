// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract RentalContract {

    // Contract owner
    address public owner;

    // State variables
    address public tenant;
    uint public rentAmount;
    uint public depositAmount;
    bool public isRented;

    // Events
    event PropertyRented(address indexed tenant, uint amount);
    event RentPaid(address indexed tenant, uint amount);
    event LeaseEnded(address indexed tenant);
    event OwnershipTransferred(address indexed oldOwner, address indexed newOwner);

    // Constructor to set initial conditions
    constructor(uint _rentAmount, uint _depositAmount) {
        owner = msg.sender;
        rentAmount = _rentAmount;
        depositAmount = _depositAmount;
        isRented = false;
    }

    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner allowed");
        _;
    }

    modifier onlyTenant() {
        require(msg.sender == tenant, "Only tenant allowed");
        _;
    }

    modifier notRented() {
        require(!isRented, "Property already rented");
        _;
    }

    modifier isCurrentlyRented() {
        require(isRented, "Property not rented");
        _;
    }

    // Function to rent the property
    function rentProperty() public payable notRented {
        require(msg.value == depositAmount, "Incorrect deposit amount");

        tenant = msg.sender;
        isRented = true;

        emit PropertyRented(tenant, msg.value);
    }

    // Function to pay rent
    function payRent() public payable onlyTenant isCurrentlyRented {
        require(msg.value == rentAmount, "Incorrect rent amount");

        payable(owner).transfer(msg.value);

        emit RentPaid(msg.sender, msg.value);
    }

    // Function to end lease
    function endLease() public onlyOwner isCurrentlyRented {
        payable(tenant).transfer(depositAmount);

        tenant = address(0);
        isRented = false;

        emit LeaseEnded(tenant);
    }

    // Function to transfer ownership
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "Invalid address");

        address oldOwner = owner;
        owner = newOwner;

        emit OwnershipTransferred(oldOwner, newOwner);
    }
}