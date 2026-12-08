// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// File: @openzeppelin/contracts/token/ERC20/IERC20.sol
// OpenZeppelin Contracts (last updated v5.4.0) (token/ERC20/IERC20.sol)


/**
 * @dev Interface of the ERC-20 standard as defined in the ERC.
 */
interface IERC20 {
    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(address account) external view returns (uint256);

    /**
     * @dev Moves a `value` amount of tokens from the caller's account to `to`.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(address to, uint256 value) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `owner` through {transferFrom}. This is
     * zero by default.
     *
     * This value changes when {approve} or {transferFrom} are called.
     */
    function allowance(address owner, address spender) external view returns (uint256);

    /**
     * @dev Sets a `value` amount of tokens as the allowance of `spender` over the
     * caller's tokens.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired value afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(address spender, uint256 value) external returns (bool);

    /**
     * @dev Moves a `value` amount of tokens from `from` to `to` using the
     * allowance mechanism. `value` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

// File: @openzeppelin/contracts/interfaces/IERC20.sol
// OpenZeppelin Contracts (last updated v5.4.0) (interfaces/IERC20.sol)

// File: @openzeppelin/contracts/utils/introspection/IERC165.sol
// OpenZeppelin Contracts (last updated v5.4.0) (utils/introspection/IERC165.sol)


/**
 * @dev Interface of the ERC-165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[ERC].
 *
 * Implementers can declare support of contract interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this contract implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[ERC section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

// File: @openzeppelin/contracts/interfaces/IERC165.sol
// OpenZeppelin Contracts (last updated v5.4.0) (interfaces/IERC165.sol)

// File: @openzeppelin/contracts/interfaces/IERC1363.sol
// OpenZeppelin Contracts (last updated v5.4.0) (interfaces/IERC1363.sol)



/**
 * @title IERC1363
 * @dev Interface of the ERC-1363 standard as defined in the https://eips.ethereum.org/EIPS/eip-1363[ERC-1363].
 *
 * Defines an extension interface for ERC-20 tokens that supports executing code on a recipient contract
 * after `transfer` or `transferFrom`, or code on a spender contract after `approve`, in a single transaction.
 */
interface IERC1363 is IERC20, IERC165 {
    /*
     * Note: the ERC-165 identifier for this interface is 0xb0202a11.
     * 0xb0202a11 ===
     *   bytes4(keccak256('transferAndCall(address,uint256)')) ^
     *   bytes4(keccak256('transferAndCall(address,uint256,bytes)')) ^
     *   bytes4(keccak256('transferFromAndCall(address,address,uint256)')) ^
     *   bytes4(keccak256('transferFromAndCall(address,address,uint256,bytes)')) ^
     *   bytes4(keccak256('approveAndCall(address,uint256)')) ^
     *   bytes4(keccak256('approveAndCall(address,uint256,bytes)'))
     */

    /**
     * @dev Moves a `value` amount of tokens from the caller's account to `to`
     * and then calls {IERC1363Receiver-onTransferReceived} on `to`.
     * @param to The address which you want to transfer to.
     * @param value The amount of tokens to be transferred.
     * @return A boolean value indicating whether the operation succeeded unless throwing.
     */
    function transferAndCall(address to, uint256 value) external returns (bool);

    /**
     * @dev Moves a `value` amount of tokens from the caller's account to `to`
     * and then calls {IERC1363Receiver-onTransferReceived} on `to`.
     * @param to The address which you want to transfer to.
     * @param value The amount of tokens to be transferred.
     * @param data Additional data with no specified format, sent in call to `to`.
     * @return A boolean value indicating whether the operation succeeded unless throwing.
     */
    function transferAndCall(address to, uint256 value, bytes calldata data) external returns (bool);

    /**
     * @dev Moves a `value` amount of tokens from `from` to `to` using the allowance mechanism
     * and then calls {IERC1363Receiver-onTransferReceived} on `to`.
     * @param from The address which you want to send tokens from.
     * @param to The address which you want to transfer to.
     * @param value The amount of tokens to be transferred.
     * @return A boolean value indicating whether the operation succeeded unless throwing.
     */
    function transferFromAndCall(address from, address to, uint256 value) external returns (bool);

    /**
     * @dev Moves a `value` amount of tokens from `from` to `to` using the allowance mechanism
     * and then calls {IERC1363Receiver-onTransferReceived} on `to`.
     * @param from The address which you want to send tokens from.
     * @param to The address which you want to transfer to.
     * @param value The amount of tokens to be transferred.
     * @param data Additional data with no specified format, sent in call to `to`.
     * @return A boolean value indicating whether the operation succeeded unless throwing.
     */
    function transferFromAndCall(address from, address to, uint256 value, bytes calldata data) external returns (bool);

    /**
     * @dev Sets a `value` amount of tokens as the allowance of `spender` over the
     * caller's tokens and then calls {IERC1363Spender-onApprovalReceived} on `spender`.
     * @param spender The address which will spend the funds.
     * @param value The amount of tokens to be spent.
     * @return A boolean value indicating whether the operation succeeded unless throwing.
     */
    function approveAndCall(address spender, uint256 value) external returns (bool);

    /**
     * @dev Sets a `value` amount of tokens as the allowance of `spender` over the
     * caller's tokens and then calls {IERC1363Spender-onApprovalReceived} on `spender`.
     * @param spender The address which will spend the funds.
     * @param value The amount of tokens to be spent.
     * @param data Additional data with no specified format, sent in call to `spender`.
     * @return A boolean value indicating whether the operation succeeded unless throwing.
     */
    function approveAndCall(address spender, uint256 value, bytes calldata data) external returns (bool);
}

// File: @openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol
// OpenZeppelin Contracts (last updated v5.5.0) (token/ERC20/utils/SafeERC20.sol)



/**
 * @title SafeERC20
 * @dev Wrappers around ERC-20 operations that throw on failure (when the token
 * contract returns false). Tokens that return no value (and instead revert or
 * throw on failure) are also supported, non-reverting calls are assumed to be
 * successful.
 * To use this library you can add a `using SafeERC20 for IERC20;` statement to your contract,
 * which allows you to call the safe operations as `token.safeTransfer(...)`, etc.
 */
library SafeERC20 {
    /**
     * @dev An operation with an ERC-20 token failed.
     */
    error SafeERC20FailedOperation(address token);

    /**
     * @dev Indicates a failed `decreaseAllowance` request.
     */
    error SafeERC20FailedDecreaseAllowance(address spender, uint256 currentAllowance, uint256 requestedDecrease);

    /**
     * @dev Transfer `value` amount of `token` from the calling contract to `to`. If `token` returns no value,
     * non-reverting calls are assumed to be successful.
     */
    function safeTransfer(IERC20 token, address to, uint256 value) internal {
        if (!_safeTransfer(token, to, value, true)) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Transfer `value` amount of `token` from `from` to `to`, spending the approval given by `from` to the
     * calling contract. If `token` returns no value, non-reverting calls are assumed to be successful.
     */
    function safeTransferFrom(IERC20 token, address from, address to, uint256 value) internal {
        if (!_safeTransferFrom(token, from, to, value, true)) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Variant of {safeTransfer} that returns a bool instead of reverting if the operation is not successful.
     */
    function trySafeTransfer(IERC20 token, address to, uint256 value) internal returns (bool) {
        return _safeTransfer(token, to, value, false);
    }

    /**
     * @dev Variant of {safeTransferFrom} that returns a bool instead of reverting if the operation is not successful.
     */
    function trySafeTransferFrom(IERC20 token, address from, address to, uint256 value) internal returns (bool) {
        return _safeTransferFrom(token, from, to, value, false);
    }

    /**
     * @dev Increase the calling contract's allowance toward `spender` by `value`. If `token` returns no value,
     * non-reverting calls are assumed to be successful.
     *
     * IMPORTANT: If the token implements ERC-7674 (ERC-20 with temporary allowance), and if the "client"
     * smart contract uses ERC-7674 to set temporary allowances, then the "client" smart contract should avoid using
     * this function. Performing a {safeIncreaseAllowance} or {safeDecreaseAllowance} operation on a token contract
     * that has a non-zero temporary allowance (for that particular owner-spender) will result in unexpected behavior.
     */
    function safeIncreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 oldAllowance = token.allowance(address(this), spender);
        forceApprove(token, spender, oldAllowance + value);
    }

    /**
     * @dev Decrease the calling contract's allowance toward `spender` by `requestedDecrease`. If `token` returns no
     * value, non-reverting calls are assumed to be successful.
     *
     * IMPORTANT: If the token implements ERC-7674 (ERC-20 with temporary allowance), and if the "client"
     * smart contract uses ERC-7674 to set temporary allowances, then the "client" smart contract should avoid using
     * this function. Performing a {safeIncreaseAllowance} or {safeDecreaseAllowance} operation on a token contract
     * that has a non-zero temporary allowance (for that particular owner-spender) will result in unexpected behavior.
     */
    function safeDecreaseAllowance(IERC20 token, address spender, uint256 requestedDecrease) internal {
        unchecked {
            uint256 currentAllowance = token.allowance(address(this), spender);
            if (currentAllowance < requestedDecrease) {
                revert SafeERC20FailedDecreaseAllowance(spender, currentAllowance, requestedDecrease);
            }
            forceApprove(token, spender, currentAllowance - requestedDecrease);
        }
    }

    /**
     * @dev Set the calling contract's allowance toward `spender` to `value`. If `token` returns no value,
     * non-reverting calls are assumed to be successful. Meant to be used with tokens that require the approval
     * to be set to zero before setting it to a non-zero value, such as USDT.
     *
     * NOTE: If the token implements ERC-7674, this function will not modify any temporary allowance. This function
     * only sets the "standard" allowance. Any temporary allowance will remain active, in addition to the value being
     * set here.
     */
    function forceApprove(IERC20 token, address spender, uint256 value) internal {
        if (!_safeApprove(token, spender, value, false)) {
            if (!_safeApprove(token, spender, 0, true)) revert SafeERC20FailedOperation(address(token));
            if (!_safeApprove(token, spender, value, true)) revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Performs an {ERC1363} transferAndCall, with a fallback to the simple {ERC20} transfer if the target has no
     * code. This can be used to implement an {ERC721}-like safe transfer that relies on {ERC1363} checks when
     * targeting contracts.
     *
     * Reverts if the returned value is other than `true`.
     */
    function transferAndCallRelaxed(IERC1363 token, address to, uint256 value, bytes memory data) internal {
        if (to.code.length == 0) {
            safeTransfer(token, to, value);
        } else if (!token.transferAndCall(to, value, data)) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Performs an {ERC1363} transferFromAndCall, with a fallback to the simple {ERC20} transferFrom if the target
     * has no code. This can be used to implement an {ERC721}-like safe transfer that relies on {ERC1363} checks when
     * targeting contracts.
     *
     * Reverts if the returned value is other than `true`.
     */
    function transferFromAndCallRelaxed(
        IERC1363 token,
        address from,
        address to,
        uint256 value,
        bytes memory data
    ) internal {
        if (to.code.length == 0) {
            safeTransferFrom(token, from, to, value);
        } else if (!token.transferFromAndCall(from, to, value, data)) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Performs an {ERC1363} approveAndCall, with a fallback to the simple {ERC20} approve if the target has no
     * code. This can be used to implement an {ERC721}-like safe transfer that rely on {ERC1363} checks when
     * targeting contracts.
     *
     * NOTE: When the recipient address (`to`) has no code (i.e. is an EOA), this function behaves as {forceApprove}.
     * Oppositely, when the recipient address (`to`) has code, this function only attempts to call {ERC1363-approveAndCall}
     * once without retrying, and relies on the returned value to be true.
     *
     * Reverts if the returned value is other than `true`.
     */
    function approveAndCallRelaxed(IERC1363 token, address to, uint256 value, bytes memory data) internal {
        if (to.code.length == 0) {
            forceApprove(token, to, value);
        } else if (!token.approveAndCall(to, value, data)) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Imitates a Solidity `token.transfer(to, value)` call, relaxing the requirement on the return value: the
     * return value is optional (but if data is returned, it must not be false).
     *
     * @param token The token targeted by the call.
     * @param to The recipient of the tokens
     * @param value The amount of token to transfer
     * @param bubble Behavior switch if the transfer call reverts: bubble the revert reason or return a false boolean.
     */
    function _safeTransfer(IERC20 token, address to, uint256 value, bool bubble) private returns (bool success) {
        bytes4 selector = IERC20.transfer.selector;

        assembly ("memory-safe") {
            let fmp := mload(0x40)
            mstore(0x00, selector)
            mstore(0x04, and(to, shr(96, not(0))))
            mstore(0x24, value)
            success := call(gas(), token, 0, 0x00, 0x44, 0x00, 0x20)
            // if call success and return is true, all is good.
            // otherwise (not success or return is not true), we need to perform further checks
            if iszero(and(success, eq(mload(0x00), 1))) {
                // if the call was a failure and bubble is enabled, bubble the error
                if and(iszero(success), bubble) {
                    returndatacopy(fmp, 0x00, returndatasize())
                    revert(fmp, returndatasize())
                }
                // if the return value is not true, then the call is only successful if:
                // - the token address has code
                // - the returndata is empty
                success := and(success, and(iszero(returndatasize()), gt(extcodesize(token), 0)))
            }
            mstore(0x40, fmp)
        }
    }

    /**
     * @dev Imitates a Solidity `token.transferFrom(from, to, value)` call, relaxing the requirement on the return
     * value: the return value is optional (but if data is returned, it must not be false).
     *
     * @param token The token targeted by the call.
     * @param from The sender of the tokens
     * @param to The recipient of the tokens
     * @param value The amount of token to transfer
     * @param bubble Behavior switch if the transfer call reverts: bubble the revert reason or return a false boolean.
     */
    function _safeTransferFrom(
        IERC20 token,
        address from,
        address to,
        uint256 value,
        bool bubble
    ) private returns (bool success) {
        bytes4 selector = IERC20.transferFrom.selector;

        assembly ("memory-safe") {
            let fmp := mload(0x40)
            mstore(0x00, selector)
            mstore(0x04, and(from, shr(96, not(0))))
            mstore(0x24, and(to, shr(96, not(0))))
            mstore(0x44, value)
            success := call(gas(), token, 0, 0x00, 0x64, 0x00, 0x20)
            // if call success and return is true, all is good.
            // otherwise (not success or return is not true), we need to perform further checks
            if iszero(and(success, eq(mload(0x00), 1))) {
                // if the call was a failure and bubble is enabled, bubble the error
                if and(iszero(success), bubble) {
                    returndatacopy(fmp, 0x00, returndatasize())
                    revert(fmp, returndatasize())
                }
                // if the return value is not true, then the call is only successful if:
                // - the token address has code
                // - the returndata is empty
                success := and(success, and(iszero(returndatasize()), gt(extcodesize(token), 0)))
            }
            mstore(0x40, fmp)
            mstore(0x60, 0)
        }
    }

    /**
     * @dev Imitates a Solidity `token.approve(spender, value)` call, relaxing the requirement on the return value:
     * the return value is optional (but if data is returned, it must not be false).
     *
     * @param token The token targeted by the call.
     * @param spender The spender of the tokens
     * @param value The amount of token to transfer
     * @param bubble Behavior switch if the transfer call reverts: bubble the revert reason or return a false boolean.
     */
    function _safeApprove(IERC20 token, address spender, uint256 value, bool bubble) private returns (bool success) {
        bytes4 selector = IERC20.approve.selector;

        assembly ("memory-safe") {
            let fmp := mload(0x40)
            mstore(0x00, selector)
            mstore(0x04, and(spender, shr(96, not(0))))
            mstore(0x24, value)
            success := call(gas(), token, 0, 0x00, 0x44, 0x00, 0x20)
            // if call success and return is true, all is good.
            // otherwise (not success or return is not true), we need to perform further checks
            if iszero(and(success, eq(mload(0x00), 1))) {
                // if the call was a failure and bubble is enabled, bubble the error
                if and(iszero(success), bubble) {
                    returndatacopy(fmp, 0x00, returndatasize())
                    revert(fmp, returndatasize())
                }
                // if the return value is not true, then the call is only successful if:
                // - the token address has code
                // - the returndata is empty
                success := and(success, and(iszero(returndatasize()), gt(extcodesize(token), 0)))
            }
            mstore(0x40, fmp)
        }
    }
}

// File: @openzeppelin/contracts/utils/StorageSlot.sol
// OpenZeppelin Contracts (last updated v5.1.0) (utils/StorageSlot.sol)
// This file was procedurally generated from scripts/generate/templates/StorageSlot.js.


/**
 * @dev Library for reading and writing primitive types to specific storage slots.
 *
 * Storage slots are often used to avoid storage conflict when dealing with upgradeable contracts.
 * This library helps with reading and writing to such slots without the need for inline assembly.
 *
 * The functions in this library return Slot structs that contain a `value` member that can be used to read or write.
 *
 * Example usage to set ERC-1967 implementation slot:
 * ```solidity
 * contract ERC1967 {
 *     // Define the slot. Alternatively, use the SlotDerivation library to derive the slot.
 *     bytes32 internal constant _IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
 *
 *     function _getImplementation() internal view returns (address) {
 *         return StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value;
 *     }
 *
 *     function _setImplementation(address newImplementation) internal {
 *         require(newImplementation.code.length > 0);
 *         StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value = newImplementation;
 *     }
 * }
 * ```
 *
 * TIP: Consider using this library along with {SlotDerivation}.
 */
library StorageSlot {
    struct AddressSlot {
        address value;
    }

    struct BooleanSlot {
        bool value;
    }

    struct Bytes32Slot {
        bytes32 value;
    }

    struct Uint256Slot {
        uint256 value;
    }

    struct Int256Slot {
        int256 value;
    }

    struct StringSlot {
        string value;
    }

    struct BytesSlot {
        bytes value;
    }

    /**
     * @dev Returns an `AddressSlot` with member `value` located at `slot`.
     */
    function getAddressSlot(bytes32 slot) internal pure returns (AddressSlot storage r) {
        assembly ("memory-safe") {
            r.slot := slot
        }
    }

    /**
     * @dev Returns a `BooleanSlot` with member `value` located at `slot`.
     */
    function getBooleanSlot(bytes32 slot) internal pure returns (BooleanSlot storage r) {
        assembly ("memory-safe") {
            r.slot := slot
        }
    }

    /**
     * @dev Returns a `Bytes32Slot` with member `value` located at `slot`.
     */
    function getBytes32Slot(bytes32 slot) internal pure returns (Bytes32Slot storage r) {
        assembly ("memory-safe") {
            r.slot := slot
        }
    }

    /**
     * @dev Returns a `Uint256Slot` with member `value` located at `slot`.
     */
    function getUint256Slot(bytes32 slot) internal pure returns (Uint256Slot storage r) {
        assembly ("memory-safe") {
            r.slot := slot
        }
    }

    /**
     * @dev Returns a `Int256Slot` with member `value` located at `slot`.
     */
    function getInt256Slot(bytes32 slot) internal pure returns (Int256Slot storage r) {
        assembly ("memory-safe") {
            r.slot := slot
        }
    }

    /**
     * @dev Returns a `StringSlot` with member `value` located at `slot`.
     */
    function getStringSlot(bytes32 slot) internal pure returns (StringSlot storage r) {
        assembly ("memory-safe") {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `StringSlot` representation of the string storage pointer `store`.
     */
    function getStringSlot(string storage store) internal pure returns (StringSlot storage r) {
        assembly ("memory-safe") {
            r.slot := store.slot
        }
    }

    /**
     * @dev Returns a `BytesSlot` with member `value` located at `slot`.
     */
    function getBytesSlot(bytes32 slot) internal pure returns (BytesSlot storage r) {
        assembly ("memory-safe") {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `BytesSlot` representation of the bytes storage pointer `store`.
     */
    function getBytesSlot(bytes storage store) internal pure returns (BytesSlot storage r) {
        assembly ("memory-safe") {
            r.slot := store.slot
        }
    }
}

// File: @openzeppelin/contracts/utils/ReentrancyGuard.sol
// OpenZeppelin Contracts (last updated v5.5.0) (utils/ReentrancyGuard.sol)



/**
 * @dev Contract module that helps prevent reentrant calls to a function.
 *
 * Inheriting from `ReentrancyGuard` will make the {nonReentrant} modifier
 * available, which can be applied to functions to make sure there are no nested
 * (reentrant) calls to them.
 *
 * Note that because there is a single `nonReentrant` guard, functions marked as
 * `nonReentrant` may not call one another. This can be worked around by making
 * those functions `private`, and then adding `external` `nonReentrant` entry
 * points to them.
 *
 * TIP: If EIP-1153 (transient storage) is available on the chain you're deploying at,
 * consider using {ReentrancyGuardTransient} instead.
 *
 * TIP: If you would like to learn more about reentrancy and alternative ways
 * to protect against it, check out our blog post
 * https://blog.openzeppelin.com/reentrancy-after-istanbul/[Reentrancy After Istanbul].
 *
 * IMPORTANT: Deprecated. This storage-based reentrancy guard will be removed and replaced
 * by the {ReentrancyGuardTransient} variant in v6.0.
 *
 * @custom:stateless
 */
abstract contract ReentrancyGuard {
    using StorageSlot for bytes32;

    // keccak256(abi.encode(uint256(keccak256("openzeppelin.storage.ReentrancyGuard")) - 1)) & ~bytes32(uint256(0xff))
    bytes32 private constant REENTRANCY_GUARD_STORAGE =
        0x9b779b17422d0df92223018b32b4d1fa46e071723d6817e2486d003becc55f00;

    // Booleans are more expensive than uint256 or any type that takes up a full
    // word because each write operation emits an extra SLOAD to first read the
    // slot's contents, replace the bits taken up by the boolean, and then write
    // back. This is the compiler's defense against contract upgrades and
    // pointer aliasing, and it cannot be disabled.

    // The values being non-zero value makes deployment a bit more expensive,
    // but in exchange the refund on every call to nonReentrant will be lower in
    // amount. Since refunds are capped to a percentage of the total
    // transaction's gas, it is best to keep them low in cases like this one, to
    // increase the likelihood of the full refund coming into effect.
    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;

    /**
     * @dev Unauthorized reentrant call.
     */
    error ReentrancyGuardReentrantCall();

    constructor() {
        _reentrancyGuardStorageSlot().getUint256Slot().value = NOT_ENTERED;
    }

    /**
     * @dev Prevents a contract from calling itself, directly or indirectly.
     * Calling a `nonReentrant` function from another `nonReentrant`
     * function is not supported. It is possible to prevent this from happening
     * by making the `nonReentrant` function external, and making it call a
     * `private` function that does the actual work.
     */
    modifier nonReentrant() {
        _nonReentrantBefore();
        _;
        _nonReentrantAfter();
    }

    /**
     * @dev A `view` only version of {nonReentrant}. Use to block view functions
     * from being called, preventing reading from inconsistent contract state.
     *
     * CAUTION: This is a "view" modifier and does not change the reentrancy
     * status. Use it only on view functions. For payable or non-payable functions,
     * use the standard {nonReentrant} modifier instead.
     */
    modifier nonReentrantView() {
        _nonReentrantBeforeView();
        _;
    }

    function _nonReentrantBeforeView() private view {
        if (_reentrancyGuardEntered()) {
            revert ReentrancyGuardReentrantCall();
        }
    }

    function _nonReentrantBefore() private {
        // On the first call to nonReentrant, _status will be NOT_ENTERED
        _nonReentrantBeforeView();

        // Any calls to nonReentrant after this point will fail
        _reentrancyGuardStorageSlot().getUint256Slot().value = ENTERED;
    }

    function _nonReentrantAfter() private {
        // By storing the original value once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _reentrancyGuardStorageSlot().getUint256Slot().value = NOT_ENTERED;
    }

    /**
     * @dev Returns true if the reentrancy guard is currently set to "entered", which indicates there is a
     * `nonReentrant` function in the call stack.
     */
    function _reentrancyGuardEntered() internal view returns (bool) {
        return _reentrancyGuardStorageSlot().getUint256Slot().value == ENTERED;
    }

    function _reentrancyGuardStorageSlot() internal pure virtual returns (bytes32) {
        return REENTRANCY_GUARD_STORAGE;
    }
}

// File: VerifiableOutcomes.sol
/// @title Verifiable Outcomes
/// @notice A neutral escrow for pay-per-outcome AI agents. The buyer escrows stablecoins,
///         the seller stakes collateral, an independent verifier audits a random sample of
///         the seller's claimed outcomes, and the contract pays only for what the audit supports.
/// @dev Only hashes and counts go on-chain, never conversation content or customer data.
///      v1 trust assumptions: one named verifier and one named arbiter per agreement, and a
///      block-hash sample seed (good enough for a demo, replace with commit-reveal or VRF later).
contract VerifiableOutcomes is ReentrancyGuard {
    using SafeERC20 for IERC20;

    // ---------------------------------------------------------------------
    // Constants and storage
    // ---------------------------------------------------------------------

    uint256 public constant BPS = 10_000;
    uint256 public constant PROTOCOL_FEE_BPS = 100; // 1% of what the seller earns
    address public immutable treasury;               // receives the protocol fee

    enum Status {
        Created,   // agreement written, waiting for buyer funding and seller stake
        Active,    // both sides have deposited
        Reported,  // seller posted its claimed count and log hash
        Audited,   // verifier posted its sample result, dispute window open
        Disputed,  // buyer or seller posted a bond, waiting for the arbiter
        Settled,   // money paid out
        Cancelled  // called off before it went Active, deposits returned
    }

    /// @notice What buyer and seller agree to up front.
    struct Terms {
        address buyer;
        address seller;
        address verifier;
        address arbiter;
        IERC20 token;                 // stablecoin used for payment, stake and fees
        uint256 pricePerOutcome;      // in token base units (USDC: 1_000_000 = $1)
        uint256 maxOutcomes;          // cap on billable outcomes this period
        uint256 sellerStake;          // seller collateral, slashed if counts are inflated
        uint256 disputeBond;          // posted by whoever opens a dispute
        uint256 verifierFeePerSample; // paid from the buyer's escrow per audited conversation
        uint256 sampleSize;           // conversations the verifier must audit
        uint256 toleranceBps;         // e.g. 500 = 5%; below (100% - tolerance) the seller is slashed
        uint256 auditWindow;          // seconds the verifier has after the report
        uint256 disputeWindow;        // seconds to dispute after the audit
        bytes32 outcomeDefinitionHash;// hash of the written definition of a "resolved" conversation
    }

    /// @notice How the agreement is progressing.
    struct State {
        Status status;
        bool funded;
        bool staked;
        uint256 claimedCount;
        bytes32 outcomeLogHash;
        bytes32 sampleSeed;      // fixed at report time; tells the verifier which conversations to audit
        uint256 auditDeadline;
        uint256 sampled;
        uint256 passed;
        uint256 passBps;         // passed / sampled, in basis points
        bytes32 auditReportHash;
        uint256 disputeDeadline;
        address disputer;
        bytes32 rulingHash;
    }

    /// @notice Where the money went at settlement (kept for Arbiscan and the demo).
    struct Payout {
        uint256 verifiedCount;
        uint256 sellerPaid;      // earnings after fee, plus unslashed stake
        uint256 buyerRefund;     // unused escrow, plus any slashed stake
        uint256 verifierPaid;
        uint256 protocolFee;
        uint256 slashed;
    }

    uint256 public agreementCount;
    mapping(uint256 => Terms) private _terms;
    mapping(uint256 => State) private _state;
    mapping(uint256 => Payout) private _payout;

    // ---------------------------------------------------------------------
    // Events (these are what show up on Arbiscan during the demo)
    // ---------------------------------------------------------------------

    event AgreementCreated(uint256 indexed id, address indexed buyer, address indexed seller, address verifier, address arbiter);
    event Funded(uint256 indexed id, uint256 amount);
    event Staked(uint256 indexed id, uint256 amount);
    event Activated(uint256 indexed id);
    event Cancelled(uint256 indexed id);
    event OutcomesReported(uint256 indexed id, uint256 claimedCount, bytes32 outcomeLogHash, bytes32 sampleSeed);
    event AuditPosted(uint256 indexed id, uint256 sampled, uint256 passed, uint256 passBps, bytes32 auditReportHash);
    event DisputeOpened(uint256 indexed id, address indexed disputer);
    event DisputeResolved(uint256 indexed id, uint256 finalPassBps, address bondWinner, bytes32 rulingHash);
    event Settled(uint256 indexed id, uint256 verifiedCount, uint256 sellerPaid, uint256 buyerRefund, uint256 verifierPaid, uint256 protocolFee, uint256 slashed);

    // ---------------------------------------------------------------------
    // Errors
    // ---------------------------------------------------------------------

    error NotAuthorized();
    error WrongStatus();
    error BadTerms();
    error AlreadyDone();
    error TooLate();
    error TooEarly();
    error BadCount();

    constructor() {
        treasury = msg.sender;
    }

    // ---------------------------------------------------------------------
    // 1. Set up
    // ---------------------------------------------------------------------

    /// @notice Buyer writes the agreement. Returns its id (the first one is 1).
    function createAgreement(Terms calldata t) external returns (uint256 id) {
        if (t.buyer != msg.sender) revert NotAuthorized();
        if (
            t.seller == address(0) || t.verifier == address(0) || t.arbiter == address(0) ||
            address(t.token) == address(0) || t.seller == t.buyer ||
            t.pricePerOutcome == 0 || t.maxOutcomes == 0 || t.sampleSize == 0 ||
            t.toleranceBps > BPS || t.auditWindow == 0 || t.disputeWindow == 0
        ) revert BadTerms();

        id = ++agreementCount;
        _terms[id] = t;
        emit AgreementCreated(id, t.buyer, t.seller, t.verifier, t.arbiter);
    }

    /// @notice How much the buyer must approve and deposit: the maximum bill plus the audit budget.
    function escrowRequired(uint256 id) public view returns (uint256) {
        Terms storage t = _terms[id];
        return t.pricePerOutcome * t.maxOutcomes + t.verifierFeePerSample * t.sampleSize;
    }

    /// @notice Buyer deposits the escrow. Call token.approve(thisContract, escrowRequired(id)) first.
    function fund(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.buyer) revert NotAuthorized();
        if (s.status != Status.Created) revert WrongStatus();
        if (s.funded) revert AlreadyDone();

        s.funded = true;
        uint256 amount = escrowRequired(id);
        t.token.safeTransferFrom(msg.sender, address(this), amount);
        emit Funded(id, amount);
        _maybeActivate(id);
    }

    /// @notice Seller locks its stake. Call token.approve(thisContract, sellerStake) first.
    function stake(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Created) revert WrongStatus();
        if (s.staked) revert AlreadyDone();

        s.staked = true;
        t.token.safeTransferFrom(msg.sender, address(this), t.sellerStake);
        emit Staked(id, t.sellerStake);
        _maybeActivate(id);
    }

    /// @notice Either side can walk away before both have deposited; deposits come back.
    function cancel(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.buyer && msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Created) revert WrongStatus();

        s.status = Status.Cancelled;
        if (s.funded) t.token.safeTransfer(t.buyer, escrowRequired(id));
        if (s.staked) t.token.safeTransfer(t.seller, t.sellerStake);
        emit Cancelled(id);
    }

    // ---------------------------------------------------------------------
    // 2. Report and audit
    // ---------------------------------------------------------------------

    /// @notice Seller posts how many outcomes it claims and a hash of its outcome log.
    ///         The contract fixes the sample seed now, so the seller cannot choose what gets audited.
    function reportOutcomes(uint256 id, uint256 claimedCount, bytes32 outcomeLogHash) external {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Active) revert WrongStatus();
        if (claimedCount == 0 || claimedCount > t.maxOutcomes) revert BadCount();

        s.status = Status.Reported;
        s.claimedCount = claimedCount;
        s.outcomeLogHash = outcomeLogHash;
        s.sampleSeed = keccak256(abi.encode(id, outcomeLogHash, blockhash(block.number - 1)));
        s.auditDeadline = block.timestamp + t.auditWindow;
        emit OutcomesReported(id, claimedCount, outcomeLogHash, s.sampleSeed);
    }

    /// @notice Verifier posts how many sampled conversations it checked and how many passed.
    function postAudit(uint256 id, uint256 sampled, uint256 passed, bytes32 auditReportHash) external {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.verifier) revert NotAuthorized();
        if (s.status != Status.Reported) revert WrongStatus();
        if (block.timestamp > s.auditDeadline) revert TooLate();
        if (sampled == 0 || passed > sampled || sampled > s.claimedCount) revert BadCount();

        s.status = Status.Audited;
        s.sampled = sampled;
        s.passed = passed;
        s.passBps = (passed * BPS) / sampled;
        s.auditReportHash = auditReportHash;
        s.disputeDeadline = block.timestamp + t.disputeWindow;
        emit AuditPosted(id, sampled, passed, s.passBps, auditReportHash);
    }

    // ---------------------------------------------------------------------
    // 3. Dispute (optional)
    // ---------------------------------------------------------------------

    /// @notice Buyer or seller challenges the audit by posting the bond.
    ///         Call token.approve(thisContract, disputeBond) first.
    function dispute(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.buyer && msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Audited) revert WrongStatus();
        if (block.timestamp > s.disputeDeadline) revert TooLate();

        s.status = Status.Disputed;
        s.disputer = msg.sender;
        if (t.disputeBond > 0) t.token.safeTransferFrom(msg.sender, address(this), t.disputeBond);
        emit DisputeOpened(id, msg.sender);
    }

    /// @notice Arbiter sets the final pass rate and the agreement settles immediately.
    ///         The disputer gets its bond back only if the ruling moved the rate in its favour;
    ///         otherwise the bond goes to the other side.
    function resolveDispute(uint256 id, uint256 finalPassBps, bytes32 rulingHash) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.arbiter) revert NotAuthorized();
        if (s.status != Status.Disputed) revert WrongStatus();
        if (finalPassBps > BPS) revert BadCount();

        bool disputerWon = s.disputer == t.buyer ? finalPassBps < s.passBps : finalPassBps > s.passBps;
        address other = s.disputer == t.buyer ? t.seller : t.buyer;
        address bondWinner = disputerWon ? s.disputer : other;

        s.passBps = finalPassBps;
        s.rulingHash = rulingHash;
        if (t.disputeBond > 0) t.token.safeTransfer(bondWinner, t.disputeBond);
        emit DisputeResolved(id, finalPassBps, bondWinner, rulingHash);

        _settle(id, true);
    }

    // ---------------------------------------------------------------------
    // 4. Settle
    // ---------------------------------------------------------------------

    /// @notice Anyone can trigger settlement once the relevant window has closed.
    ///         - Audited and the dispute window is over: pay at the audited pass rate.
    ///         - Reported but the verifier missed its deadline: the seller's count stands.
    function settle(uint256 id) external nonReentrant {
        State storage s = _state[id];
        if (s.status == Status.Audited) {
            if (block.timestamp <= s.disputeDeadline) revert TooEarly();
            _settle(id, true);
        } else if (s.status == Status.Reported) {
            if (block.timestamp <= s.auditDeadline) revert TooEarly();
            s.passBps = BPS; // no audit arrived, so the seller's claim is paid in full
            _settle(id, false);
        } else {
            revert WrongStatus();
        }
    }

    /// @notice What settlement would pay right now, without moving any money. Handy for the demo.
    function previewSettlement(uint256 id) external view returns (Payout memory p) {
        State storage s = _state[id];
        if (s.status == Status.Audited || s.status == Status.Disputed) {
            p = _compute(id, s.passBps, true);
        } else if (s.status == Status.Reported) {
            p = _compute(id, BPS, false);
        } else if (s.status == Status.Settled) {
            p = _payout[id];
        }
    }

    function _settle(uint256 id, bool audited) internal {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        Payout memory p = _compute(id, s.passBps, audited);

        s.status = Status.Settled;
        _payout[id] = p;

        if (p.sellerPaid > 0) t.token.safeTransfer(t.seller, p.sellerPaid);
        if (p.buyerRefund > 0) t.token.safeTransfer(t.buyer, p.buyerRefund);
        if (p.verifierPaid > 0) t.token.safeTransfer(t.verifier, p.verifierPaid);
        if (p.protocolFee > 0) t.token.safeTransfer(treasury, p.protocolFee);

        emit Settled(id, p.verifiedCount, p.sellerPaid, p.buyerRefund, p.verifierPaid, p.protocolFee, p.slashed);
    }

    /// @dev Payment = claimed count x pass rate x price (the "lower count").
    ///      If the pass rate falls below (100% - tolerance), the seller's stake is slashed to the
    ///      buyer by the value of the disallowed outcomes, capped at the stake.
    function _compute(uint256 id, uint256 passBps, bool audited) internal view returns (Payout memory p) {
        Terms storage t = _terms[id];
        State storage s = _state[id];

        p.verifiedCount = (s.claimedCount * passBps) / BPS;
        uint256 gross = p.verifiedCount * t.pricePerOutcome;
        p.protocolFee = (gross * PROTOCOL_FEE_BPS) / BPS;

        if (passBps + t.toleranceBps < BPS) {
            uint256 shortfallValue = (s.claimedCount - p.verifiedCount) * t.pricePerOutcome;
            p.slashed = shortfallValue < t.sellerStake ? shortfallValue : t.sellerStake;
        }

        if (audited) {
            uint256 billedSamples = s.sampled < t.sampleSize ? s.sampled : t.sampleSize;
            p.verifierPaid = billedSamples * t.verifierFeePerSample;
        }

        p.sellerPaid = gross - p.protocolFee + (t.sellerStake - p.slashed);
        p.buyerRefund = escrowRequired(id) - gross - p.verifierPaid + p.slashed;
    }

    // ---------------------------------------------------------------------
    // Read helpers (use these in Remix or Arbiscan "Read Contract")
    // ---------------------------------------------------------------------

    function getTerms(uint256 id) external view returns (Terms memory) {
        return _terms[id];
    }

    function getState(uint256 id) external view returns (State memory) {
        return _state[id];
    }

    function getPayout(uint256 id) external view returns (Payout memory) {
        return _payout[id];
    }

    function _maybeActivate(uint256 id) internal {
        State storage s = _state[id];
        if (s.funded && s.staked) {
            s.status = Status.Active;
            emit Activated(id);
        }
    }
}
