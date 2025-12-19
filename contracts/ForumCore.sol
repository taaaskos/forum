// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";
import {euint32} from "@fhevm/solidity/lib/FHE.sol";

// forum with encrypted messages
contract ForumCore is ZamaEthereumConfig {
    struct Topic {
        address creator;
        string title;
        euint32 content;      // encrypted topic content
        uint256 createdAt;
        uint256 replyCount;
    }
    
    struct Reply {
        address author;
        euint32 content;
        uint256 parentId;     // 0 if reply to topic, else reply ID
        uint256 timestamp;
    }
    
    mapping(uint256 => Topic) public topics;
    mapping(uint256 => Reply[]) public replies;
    uint256 public topicCounter;
    
    event TopicCreated(uint256 indexed topicId, address creator);
    event ReplyAdded(uint256 indexed topicId, uint256 replyId);
    
    function createTopic(
        string memory title,
        euint32 encryptedContent
    ) external returns (uint256 topicId) {
        topicId = topicCounter++;
        topics[topicId] = Topic({
            creator: msg.sender,
            title: title,
            content: encryptedContent,
            createdAt: block.timestamp,
            replyCount: 0
        });
        emit TopicCreated(topicId, msg.sender);
    }
    
    function addReply(
        uint256 topicId,
        uint256 parentId,
        euint32 encryptedContent
    ) external returns (uint256 replyId) {
        require(topics[topicId].createdAt > 0, "Topic not found");
        
        replies[topicId].push(Reply({
            author: msg.sender,
            content: encryptedContent,
            parentId: parentId,
            timestamp: block.timestamp
        }));
        
        replyId = replies[topicId].length - 1;
        topics[topicId].replyCount++;
        emit ReplyAdded(topicId, replyId);
    }
    
    function getReplyCount(uint256 topicId) external view returns (uint256) {
        return replies[topicId].length;
    }
}

