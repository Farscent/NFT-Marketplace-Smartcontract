// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title Simple ETH-based NFT marketplace
/// @notice Users can list NFTs they own and others can buy them using ETH
contract NFTMarketplace is ReentrancyGuard {
    struct Listing {
        address nftAddress; // NFT contract address
        uint256 tokenId;    // Token ID being sold
        address seller;     // Current owner
        uint256 price;      // Price in wei (1 ETH = 1e18 wei)
        bool active;        // Is the listing still valid?
    }

    // Auto-incremented ID for each listing
    uint256 private _nextListingId;

    // listingId => Listing
    mapping(uint256 => Listing) public listings;

    event Listed(
        uint256 indexed listingId,
        address indexed nftAddress,
        uint256 indexed tokenId,
        address seller,
        uint256 price
    );

    event Cancelled(uint256 indexed listingId);
    event Purchased(uint256 indexed listingId, address indexed buyer);

    /// @notice List an NFT that you own
    /// @dev You must approve this marketplace to transfer your NFT
    function listNFT(
        address nftAddress,
        uint256 tokenId,
        uint256 price
    ) external nonReentrant {
        require(price > 0, "Price must be > 0");

        IERC721 nft = IERC721(nftAddress);

        // 1) Ensure caller owns the NFT
        require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");

        // 2) Ensure marketplace is allowed to transfer this NFT
        require(
            nft.getApproved(tokenId) == address(this) ||
                nft.isApprovedForAll(msg.sender, address(this)),
            "Marketplace not approved"
        );

        _nextListingId++;
        uint256 listingId = _nextListingId;

        listings[listingId] = Listing({
            nftAddress: nftAddress,
            tokenId: tokenId,
            seller: msg.sender,
            price: price,
            active: true
        });

        emit Listed(listingId, nftAddress, tokenId, msg.sender, price);
    }

    /// @notice Cancel a listing you created
    function cancelListing(uint256 listingId) external nonReentrant {
        Listing storage listing = listings[listingId];

        require(listing.active, "Listing not active");
        require(listing.seller == msg.sender, "Not seller");

        listing.active = false;

        emit Cancelled(listingId);
    }

    /// @notice Buy a listed NFT by paying the exact price in ETH
    function buy(uint256 listingId) external payable nonReentrant {
        Listing storage listing = listings[listingId];

        require(listing.active, "Listing not active");
        require(msg.value == listing.price, "Incorrect price");

        // Mark listing inactive so it can't be bought twice
        listing.active = false;

        // 1) Pay the seller
        (bool sent, ) = payable(listing.seller).call{value: msg.value}("");
        require(sent, "Payment failed");

        // 2) Transfer the NFT to the buyer
        IERC721(listing.nftAddress).safeTransferFrom(
            listing.seller,
            msg.sender,
            listing.tokenId
        );

        emit Purchased(listingId, msg.sender);
    }
}
