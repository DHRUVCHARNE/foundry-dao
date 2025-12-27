# 🏛️ Simple DAO (Governor + Timelock)

A **minimal on-chain DAO** using OpenZeppelin Governor, Timelock, and an ERC20Votes token.  
Governance controls a simple `Box` contract that stores a number.

---

## 🧩 Contracts

- 🪙 **MyGovToken**  
  ERC20 + Votes token used for governance (delegation required to vote).

- 🗳️ **MyGovernor**  
  Handles proposals, voting, quorum, and execution via timelock.

- ⏳ **TimeLock**  
  Enforces a delay between proposal approval and execution.

- 📦 **Box**  
  Stores a `uint256`. Ownership is transferred to the timelock, so **only governance can update it**.

---

## ⚙️ Governance Params

- ⏱️ Voting Delay: `7200` blocks  
- 🗓️ Voting Period: `50400` blocks  
- 🧮 Quorum: `4%`  
- 🔒 Timelock Delay: `1 hour`

---

## 🔄 Flow

1. 📝 Propose a change (e.g. `Box.store(121)`)
2. 🗳️ Vote using delegated tokens
3. ⏳ Queue in Timelock
4. 🚀 Execute after delay

---

## 🧪 Tests

Full lifecycle tested with Foundry:
```bash
forge test
