// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface ERC20 {
    function transfer(address to, uint amount) external returns (bool);
    function transferFrom(address from, address to, uint amount) external returns (bool);
}

contract Vault {

    mapping(address => uint) private ethBalance;
    mapping(address => mapping(address => uint)) private tokenBalance;

    function depositETH() external payable {
        require(msg.value != 0, "zero");
        ethBalance[msg.sender] += msg.value;
    }

    function ethOf(address user) external view returns (uint) {
        return ethBalance[user];
    }

    function withdrawETH(uint amount) external {
        require(ethBalance[msg.sender] >= amount, "not enough");

        ethBalance[msg.sender] -= amount;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "failed");
    }

    // -------- ERC20 --------

    function depositToken(address token, uint amount) external {
        require(amount > 0, "zero");

        ERC20 t = ERC20(token);
        require(t.transferFrom(msg.sender, address(this), amount), "transfer fail");

        tokenBalance[msg.sender][token] += amount;
    }

    function tokenOf(address user, address token) external view returns (uint) {
        return tokenBalance[user][token];
    }

    function withdrawToken(address token, uint amount) external {
        require(tokenBalance[msg.sender][token] >= amount, "not enough");

        tokenBalance[msg.sender][token] -= amount;
        require(ERC20(token).transfer(msg.sender, amount), "transfer fail");
    }

    receive() external payable {
        ethBalance[msg.sender] += msg.value;
    }
}
