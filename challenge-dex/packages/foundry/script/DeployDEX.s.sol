//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../contracts/Balloons.sol";
import "../contracts/DEX.sol";
import "./DeployHelpers.s.sol";

contract DeployDEX is ScaffoldETHDeploy {
    function run() external ScaffoldEthDeployerRunner {
        Balloons balloons = new Balloons();
        console.logString(string.concat("Balloons deployed at: ", vm.toString(address(balloons))));

        DEX dex = new DEX(address(balloons));
        console.logString(string.concat("DEX deployed at: ", vm.toString(address(dex))));

        // CHECKPOINT 2: Uncomment and replace YOUR_FRONTEND_ADDRESS to send 10 BAL to your frontend
        // balloons.transfer(YOUR_FRONTEND_ADDRESS, 10 ether);

        balloons.approve(address(dex), 5 ether);
        dex.init{value: 0.005 ether}(5 ether);
    }
}
