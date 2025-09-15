// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

/**
 * V1: 计数器（UUPS）
 * - initialize(owner, start) 作为“构造器替代”
 * - increment() / get()
 */
contract CounterV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    uint256 internal _count;

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers(); // 阻止实现合约被直接初始化
    }

    function initialize(address initialOwner, uint256 start) public initializer {
        __UUPSUpgradeable_init();
        __Ownable_init(initialOwner);
        _count = start;
    }

    function increment() external {
        _count += 1;
    }

    function get() external view returns (uint256) {
        return _count;
    }

    // UUPS 升级权限控制
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}

    // 便于测试区分版本
    function version() external pure virtual returns (string memory) {
        return "V1";
    }

    // 预留存储空位，避免未来变量追加导致继承链冲突
    uint256[50] private __gap;
}
