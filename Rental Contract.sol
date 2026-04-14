// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract RentalContract {

    // Contract owner
    address payable public owner;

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

    // Constructor
    constructor(uint _rentAmount, uint _depositAmount) {
        owner = payable(msg.sender);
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

    // Rent the property (pay deposit)
    function rentProperty() public payable notRented {
        require(msg.value == depositAmount, "Incorrect deposit amount");

        tenant = msg.sender;
        isRented = true;

        emit PropertyRented(tenant, msg.value);
    }

    // Pay rent (FIXED: uses call instead of transfer)
    function payRent() public payable onlyTenant isCurrentlyRented {
        require(msg.value == rentAmount, "Incorrect rent amount");

        (bool sent, ) = owner.call{value: msg.value}("");
        require(sent, "Failed to send rent");

        emit RentPaid(msg.sender, msg.value);
    }

    // End lease (FIXED: uses call instead of transfer)
    function endLease() public onlyOwner isCurrentlyRented {
        address oldTenant = tenant;

        (bool sent, ) = tenant.call{value: depositAmount}("");
        require(sent, "Failed to return deposit");

        tenant = address(0);
        isRented = false;

        emit LeaseEnded(oldTenant);
    }

    // Transfer ownership
    function transferOwnership(address payable newOwner) public onlyOwner {
        require(newOwner != address(0), "Invalid address");

        address oldOwner = owner;
        owner = newOwner;

        emit OwnershipTransferred(oldOwner, newOwner);
    }
}