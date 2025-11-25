// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

/// @title Simple ERC-721 NFT for your marketplace
/// @notice Any user can mint an NFT with a metadata URI
contract MyNFT is ERC721URIStorage {
    // Auto-incremented token ID counter
    uint256 private _nextTokenId;

    /// @dev Constructor sets collection name + symbol, and initializes counter
    constructor() ERC721("My NFT Collection", "MNFT") {
        // Start token IDs at 1 for convenience
        _nextTokenId = 1;
    }

    /// @dev Mints a new NFT to the caller (msg.sender)
    /// @param tokenURI The metadata URI (e.g. "ipfs://Qm.../metadata.json")
    /// @return tokenId The newly minted token ID
    function mint(string memory tokenURI) external returns (uint256 tokenId) {
        // 1) Use current counter as tokenId
        tokenId = _nextTokenId;

        // 2) Increment counter for next mint
        _nextTokenId++;

        // 3) Mint NFT to the caller
        _safeMint(msg.sender, tokenId);

        // 4) Save metadata URI so UIs/marketplaces know where to fetch data
        _setTokenURI(tokenId, tokenURI);
    }
}
