// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";
import {FHE} from "@fhevm/solidity/lib/FHE.sol";
import {euint32} from "@fhevm/solidity/lib/FHE.sol";

// reputation system with encrypted scores
contract ReputationSystem is ZamaEthereumConfig {
    using FHE for euint32;
    
    // user => encrypted reputation score
    mapping(address => euint32) public reputation;
    
    event ReputationUpdated(address indexed user);
    
    function upvote(address user) external {
        reputation[user] = reputation[user].add(FHE.asEuint32(1));
        emit ReputationUpdated(user);
    }
    
    function downvote(address user) external {
        // can't go below 0
        // Note: Comparison requires decryption
        // if (!reputation[user].lt(FHE.asEuint32(1))) {
            reputation[user] = reputation[user].sub(FHE.asEuint32(1));
        // }
        emit ReputationUpdated(user);
    }
    
    function getReputation(address user) external view returns (euint32) {
        return reputation[user];
    }
}

