// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {CounterV1} from "./counterv1.sol";

/**
 * V2: 在 V1 基础上新增功能
 * - 新增 decrement()
 * - 覆盖 version() => "V2"
 * 注意：保持与 V1 相同的存储布局（继承 V1 即可）。
 */
contract CounterV2 is CounterV1 {
    function decrement() external {
        require(_count > 0, "UNDERFLOW");
        _count -= 1;
    }

    function version() external pure override returns (string memory) {
        return "V2";
    }
}

