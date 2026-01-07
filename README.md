A comprehensive smart contract system for tracking food products from farm to plate, ensuring transparency, accountability, and food safety throughout the entire supply chain.

## 🎯 Project Overview

FoodChain is a blockchain-based food traceability system built on the Stacks blockchain using Clarity smart contracts. It enables complete tracking of food products through every stage of the supply chain, from production at farms to consumption by end users.

## 🌟 Key Features

### Core Functionality
- **Product Registration**: Register new food products with detailed information
- **Supply Chain Tracking**: Track products through multiple stages (farm → processor → distributor → retailer → consumer)
- **Quality Control**: Record quality checks and certifications at each stage
- **Ownership Transfer**: Securely transfer ownership between supply chain participants
- **Recall Management**: Efficient product recall system with instant traceability
- **Certification Tracking**: Track organic, fair-trade, and other certifications

### Transparency & Trust
- **Immutable Records**: All transactions and updates are permanently recorded on the blockchain
- **Public Verification**: Anyone can verify the authenticity and journey of food products
- **Audit Trail**: Complete history of all product interactions and quality checks

## 🏗️ System Architecture

### Supply Chain Stages
1. **Farm/Producer** - Origin of the food product
2. **Processor** - Processing and packaging facilities
3. **Distributor** - Wholesale distribution centers
4. **Retailer** - Retail stores and markets
5. **Consumer** - End consumers

### Data Tracking
- Product origins and farming methods
- Processing dates and methods
- Transportation conditions
- Storage requirements and conditions
- Quality certifications
- Recall status and alerts

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- Node.js and npm

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd FoodChain
```

2. Install dependencies:
```bash
npm install
```

3. Check contract validity:
```bash
clarinet check
```

### Usage

#### Registering a New Product
Products are registered with comprehensive information including origin, type, and initial quality data.

#### Tracking Through Supply Chain
Each participant in the supply chain can update the product's status, location, and quality information.

#### Quality Assurance
Quality checks can be recorded at any stage, creating a complete quality history.

#### Consumer Verification
Consumers can verify the complete journey and authenticity of their food products.

## 📋 Smart Contract Functions

### Core Functions
- `register-product`: Register a new food product
- `update-product-stage`: Move product to next supply chain stage
- `add-quality-check`: Record quality inspection results
- `transfer-ownership`: Transfer product ownership
- `initiate-recall`: Start product recall process
- `verify-product`: Verify product authenticity and history

### Read-Only Functions
- `get-product-info`: Retrieve complete product information
- `get-product-history`: Get full supply chain history
- `get-quality-records`: Get all quality check records
- `is-product-recalled`: Check if product is under recall

## 🔐 Security Features

- **Permission Controls**: Only authorized participants can update product information
- **Data Integrity**: Immutable blockchain storage prevents tampering
- **Transparency**: All updates are publicly verifiable
- **Recall Safety**: Instant recall capabilities for food safety incidents

## 🧪 Testing

Run the test suite:
```bash
clarinet test
```

## 📝 Documentation

- Smart contract documentation available in `/docs`
- API reference for integration partners
- Supply chain participant guidelines

## 🤝 Contributing

We welcome contributions to improve the FoodChain system. Please read our contributing guidelines and submit pull requests for review.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🌱 Sustainability Impact

FoodChain promotes:
- **Reduced Food Waste**: Better tracking reduces spoilage and waste
- **Sustainable Farming**: Transparency encourages sustainable practices
- **Consumer Awareness**: Informed consumers make better food choices
- **Supply Chain Efficiency**: Optimized logistics and reduced fraud

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/docs/write-smart-contracts/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)

---

**Built with 💚 for a more transparent and sustainable food system**