# Speedrun Ethereum · 5 challenge

Năm bài thực hành về NFT, gọi vốn, mua bán token, trò chơi xúc xắc và sàn giao dịch phi tập trung. Mỗi thư mục là một dự án **Scaffold-ETH 2** độc lập, dùng **Solidity và Foundry** cho hợp đồng thông minh, **Next.js** cho giao diện.

## Ứng dụng và hợp đồng đã triển khai

Các liên kết Etherscan mở trực tiếp trang hợp đồng trên **Ethereum Sepolia** (chain ID `11155111`). Chọn tên bài để xem mã nguồn hoặc chọn ứng dụng để mở thẳng màn hình thực hành.

| Challenge | Ứng dụng trên Vercel | Hợp đồng chính trên Etherscan | Hợp đồng đi kèm |
| --- | --- | --- | --- |
| [Tokenization](challenge-tokenization/) | [Bộ sưu tập NFT](https://challenge-tokenization-ashen-pi.vercel.app/myNFTs) | [YourCollectible](https://sepolia.etherscan.io/address/0x1ea4edae4409c2043f7461eef05d289ca7f448a4) | — |
| [Crowdfunding](challenge-crowdfunding/) | [Góp vốn](https://challenge-crowdfunding-zeta.vercel.app/crowdfund) | [CrowdFund](https://sepolia.etherscan.io/address/0x979e1460df3c1ff21c30389457755ba579464c52) | [FundingRecipient](https://sepolia.etherscan.io/address/0x3e921a60a4c7002f59e6059911f22356a81faa30) |
| [Token Vendor](challenge-token-vendor/) | [Mua bán GLD](https://challenge-token-vendor-henna.vercel.app/token-vendor) | [Vendor](https://sepolia.etherscan.io/address/0x2d27d50834ab220a312363d2ca43354d56be95b0) | [YourToken](https://sepolia.etherscan.io/address/0x97b64021d9bf6f1b2d47d510d6209cf11592e1bd) |
| [Dice Game](challenge-dice-game/) | [Xúc xắc](https://challenge-dice-game-gray.vercel.app/dice) | [RiggedRoll](https://sepolia.etherscan.io/address/0xca909c417c7b5ecd76db4df452116060b0be28ae) | [DiceGame](https://sepolia.etherscan.io/address/0xe767206bc38103041486fbf68561bf4f64d9b25a) |
| [DEX](challenge-dex/) | [Đổi ETH và BAL](https://challenge-dex-one-omega.vercel.app/dex) | [DEX](https://sepolia.etherscan.io/address/0x235b6904e8afe8cd73a5a698985d6b8502926b61) | [Balloons](https://sepolia.etherscan.io/address/0xcf309618827f91c6505b1bee50c4682b8921ad1c) |

> [!NOTE]
> **Tokenization** trên Vercel hiện chỉ có địa chỉ `YourCollectible` trên mạng cục bộ (chain ID `31337`). Hợp đồng Sepolia đã được triển khai và có trong [cấu hình của repo](challenge-tokenization/packages/nextjs/contracts/deployedContracts.ts#L675-L677). Để tương tác với hợp đồng này, hãy [chạy giao diện từ mã nguồn](#chạy-và-kiểm-thử) và kết nối ví với Sepolia.

## Các file đã triển khai hoặc chỉnh sửa

### Tokenization

- [YourCollectible.sol](challenge-tokenization/packages/foundry/contracts/YourCollectible.sol) có sẵn trong bộ khung. Hàm `mintItem` tạo NFT ERC-721 với ID tăng dần và gắn URI trỏ tới metadata trên IPFS.
- [parseArgs.js](challenge-tokenization/packages/foundry/scripts-js/parseArgs.js) bổ sung hỗ trợ triển khai bằng Foundry trên Windows và tạo ABI cho giao diện. [scaffold.config.ts](challenge-tokenization/packages/nextjs/scaffold.config.ts) chọn mạng Sepolia.

### Crowdfunding

- [CrowdFund.sol](challenge-crowdfunding/packages/foundry/contracts/CrowdFund.sol) ghi nhận số ETH từng ví đóng góp. Sau 30 giây, khi có người gọi `execute()`, hợp đồng chuyển tiền đến [FundingRecipient.sol](challenge-crowdfunding/packages/foundry/contracts/FundingRecipient.sol) nếu quỹ đạt 1 ETH. Nếu chưa đạt, người góp vốn có thể rút lại phần của mình bằng `withdraw()`.

### Token Vendor

- [YourToken.sol](challenge-token-vendor/packages/foundry/contracts/YourToken.sol) tạo 1.000 token ERC-20 Gold (`GLD`). [Vendor.sol](challenge-token-vendor/packages/foundry/contracts/Vendor.sol) cho phép mua và bán lại theo tỷ giá 100 GLD cho 1 ETH. Chỉ chủ sở hữu được rút ETH từ quầy.
- [DeployYourToken.s.sol](challenge-token-vendor/packages/foundry/script/DeployYourToken.s.sol) triển khai cả hai hợp đồng và chuyển toàn bộ nguồn cung ban đầu cho `Vendor`.

### Dice Game

- [RiggedRoll.sol](challenge-dice-game/packages/foundry/contracts/RiggedRoll.sol) triển khai chức năng nhận ETH, tương tác với [DiceGame.sol](challenge-dice-game/packages/foundry/contracts/DiceGame.sol) qua `riggedRoll()` và giới hạn quyền rút tiền cho chủ sở hữu.
- [DeployDiceGame.s.sol](challenge-dice-game/packages/foundry/script/DeployDiceGame.s.sol) triển khai `DiceGame` và truyền địa chỉ của nó cho `RiggedRoll`.

### DEX

- [DEX.sol](challenge-dex/packages/foundry/contracts/DEX.sol) định giá theo công thức `x × y = k`, thu phí 0,3% mỗi lần đổi ETH và BAL, đồng thời quản lý phần thanh khoản của từng ví.
- [IDEX.sol](challenge-dex/packages/foundry/contracts/IDEX.sol) đồng bộ thứ tự tham số của sự kiện `EthToTokenSwap`. [DeployDEX.s.sol](challenge-dex/packages/foundry/script/DeployDEX.s.sol) khởi tạo bể thanh khoản với 0,005 ETH và 5 BAL.

Ở cả năm bài, `packages/nextjs/scaffold.config.ts` chọn mạng Sepolia và `packages/nextjs/contracts/deployedContracts.ts` lưu địa chỉ cùng ABI được tạo sau khi triển khai. Riêng Token Vendor, Dice Game và DEX còn cập nhật `packages/foundry/scripts-js/parseArgs.js` và `packages/foundry/Makefile` để chỉ định ví gửi giao dịch bằng `--sender`.

## Chạy và kiểm thử

Cần có Git, Foundry, Node.js từ 22.13 và Yarn 4. Các thư viện Solidity được quản lý bằng Git submodule. Ví dụ dưới đây chạy Tokenization với hợp đồng Sepolia đã triển khai.

```sh
git clone https://github.com/0xTona/speedrun-challenges.git
cd speedrun-challenges
git submodule update --init
cd challenge-tokenization
yarn install
yarn test
yarn start
```

Mở [localhost:3000](http://localhost:3000) và chọn Sepolia trong ví. Để chạy bài khác, thay `challenge-tokenization` bằng tên thư mục tương ứng ở bảng trên.

**Kết quả kiểm thử Foundry** · 51/51 ca kiểm thử đạt.

| Bộ kiểm thử | Số ca đạt |
| --- | ---: |
| [YourCollectible.t.sol](challenge-tokenization/packages/foundry/test/YourCollectible.t.sol) | 4/4 |
| [CrowdFund.t.sol](challenge-crowdfunding/packages/foundry/test/CrowdFund.t.sol) | 13/13 |
| [Vendor.t.sol](challenge-token-vendor/packages/foundry/test/Vendor.t.sol) | 14/14 |
| [RiggedRoll.t.sol](challenge-dice-game/packages/foundry/test/RiggedRoll.t.sol) | 8/8 |
| [DEX.t.sol](challenge-dex/packages/foundry/test/DEX.t.sol) | 12/12 |
