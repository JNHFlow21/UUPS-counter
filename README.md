## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

-   **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
-   **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
-   **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
-   **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```

**UUPS 可升级计数器指南**

- **概念**: 代理持久化状态，逻辑在实现合约；外部始终与代理交互。
- **标准**: UUPS 遵循 ERC-1822，状态槽位遵循 ERC-1967。
- **角色**: 升级权限由实现合约的 `_authorizeUpgrade` 控制，常用 `onlyOwner`/角色控制。
- **约束**: 不用构造器/immutable；用 `initialize`/`reinitializer`；严守存储布局不变（只追加）。

**实现步骤（V1）**

- **可升级基类**: 从 `@openzeppelin/contracts-upgradeable/...` 引入 `Initializable`、`UUPSUpgradeable`、`OwnableUpgradeable`。
- **禁用构造器**: 在构造器调用 `_disableInitializers()`，防止实现合约被直接初始化。
- **初始化函数**: `initialize(...) external initializer` 中依次调用父类初始化（如 `__Ownable_init(owner)`、`__UUPSUpgradeable_init()`）并设置初始状态。
- **存储布局**: 变量仅追加不重排/删除；需被后续版本访问的变量设为 `internal`；可预留 `__gap`。
- **升级授权**: 覆盖 `_authorizeUpgrade(address)` 并用 `onlyOwner` 或角色限制。

**部署与交互（V1）**

- **推荐代理**: `ERC1967Proxy`。
- **部署流程**: 部署实现合约后，以 `abi.encodeWithSelector(Impl.initialize.selector, ... )` 作为构造参数为代理初始化。
- **交互方式**: 始终使用“实现合约 ABI + 代理地址”调用读写函数。

**升级到 V2**

- **保持布局**: 通过继承 V1 保持变量顺序与数量；新增变量仅追加。
- **新增逻辑**: 可新增函数/覆盖函数；如新增状态，使用 `reinitializer(2)` 初始化它。
- **调用接口（OZ v5）**: 仅使用 `upgradeToAndCall(address, bytes)`；无额外调用时第二参传空字节串 `bytes("")`。

**测试与验证**

- **必测场景**: 初始化与基本功能、升级流程、状态保留与新功能、权限限制、实现合约直调保护、初始化防护。
- **本仓库测试**: `test/CounterUUPS.t.sol` 覆盖部署与升级流程，验证状态保留与新增函数。

**常见坑位**

- **混用库**: 必须使用 `contracts-upgradeable` 版本并调用 `__Xxx_init`，不要引错非 upgradeable 版本。
- **构造器/immutable**: 升级模式下不适用；改为初始化函数与普通状态变量。
- **破坏布局**: 不要重排/删除已有变量；仅追加。建议用 `forge inspect <Contract> storage-layout` 对比布局。
- **初始化与权限**: 漏掉 `_disableInitializers()` 或 `_authorizeUpgrade` 不严格会造成安全风险。

**实践清单（建议顺序）**

- **选择模式**: UUPS。
- **实现 V1**: 引用 upgradeable 基类、写 `initialize`、功能函数、`_authorizeUpgrade`。
- **写测试（V1）**: 用 `ERC1967Proxy` 部署并初始化，验证读写与权限。
- **实现 V2**: 继承 V1，保持布局，仅追加变量/函数，必要时 `reinitializer(2)`。
- **写测试（升级）**: 通过代理 `upgradeToAndCall` 升级，验证状态保留与新增功能；测试权限限制。

**仓库文件**

- `src/counterv1.sol`: UUPS V1 实现，`initialize`、`increment`、`get`、`version`、`_authorizeUpgrade`。
- `src/counterv2.sol`: 在 V1 上新增 `decrement`，覆盖 `version`。
- `test/CounterUUPS.t.sol`: 使用 `ERC1967Proxy` 的部署与升级测试。

**命令速查**

- **编译**: `forge build`
- **测试**: `forge test`
- **存储布局**: `forge inspect CounterV1 storage-layout`

**进阶建议**

- **角色化升级**: 用 `AccessControlUpgradeable` 管理 `UPGRADER_ROLE`。
- **冻结升级**: 增加永久关闭升级的开关（在 `_authorizeUpgrade` 中生效）。
- **脚本化**: 使用 Foundry `script/` 脚本一键部署实现、代理、升级。
