// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract AvatarNFT is ERC721, ERC721URIStorage, Ownable {
    using Strings for uint256;
    
    uint256 private _tokenIdCounter;
    uint256 public mintPrice = 0.001 ether; // قیمت mint (می‌تونی تغییر بدی)
    uint256 public maxSupply = 10000; // حداکثر تعداد NFT
    
    // Mapping from wallet address to their minted avatar
    mapping(address => uint256) public walletToAvatar;
    mapping(uint256 => AvatarMetadata) public avatarMetadata;
    
    struct AvatarMetadata {
        uint256 seed;
        uint256 timestamp;
        address creator;
    }
    
    event AvatarMinted(address indexed owner, uint256 indexed tokenId, uint256 seed);
    
    constructor() ERC721("Web3Avatar", "W3A") Ownable(msg.sender) {
        _tokenIdCounter = 0;
    }
    
    /**
     * @dev Mint a new avatar NFT
     * @param seed The seed used to generate the avatar (from frontend)
     * @param tokenURI The metadata URI (IPFS link)
     */
    function mintAvatar(uint256 seed, string memory tokenURI) public payable {
        require(_tokenIdCounter < maxSupply, "Max supply reached");
        require(msg.value >= mintPrice, "Insufficient payment");
        require(walletToAvatar[msg.sender] == 0, "Already minted an avatar");
        
        _tokenIdCounter++;
        uint256 newTokenId = _tokenIdCounter;
        
        _safeMint(msg.sender, newTokenId);
        _setTokenURI(newTokenId, tokenURI);
        
        walletToAvatar[msg.sender] = newTokenId;
        avatarMetadata[newTokenId] = AvatarMetadata({
            seed: seed,
            timestamp: block.timestamp,
            creator: msg.sender
        });
        
        emit AvatarMinted(msg.sender, newTokenId, seed);
    }
    
    /**
     * @dev Get avatar token ID for a specific wallet
     */
    function getAvatarByWallet(address wallet) public view returns (uint256) {
        return walletToAvatar[wallet];
    }
    
    /**
     * @dev Check if wallet has minted an avatar
     */
    function hasAvatar(address wallet) public view returns (bool) {
        return walletToAvatar[wallet] != 0;
    }
    
    /**
     * @dev Update mint price (only owner)
     */
    function setMintPrice(uint256 newPrice) public onlyOwner {
        mintPrice = newPrice;
    }
    
    /**
     * @dev Withdraw contract balance (only owner)
     */
    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        payable(owner()).transfer(balance);
    }
    
    /**
     * @dev Get total minted count
     */
    function totalMinted() public view returns (uint256) {
        return _tokenIdCounter;
    }
    
    // Required overrides
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }
    
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}