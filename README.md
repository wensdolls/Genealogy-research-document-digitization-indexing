# Genealogy Research Document Digitization Indexing

A blockchain-based family history platform for scanning historical records, extracting vital data, and building searchable ancestry databases.

## Overview

This platform leverages Clarity smart contracts to create a decentralized system for managing genealogical research. It enables digitization of historical records, extraction of vital information, indexing of documents, and building comprehensive searchable databases to support ancestry research.

## Features

- **Historical Record Digitization**: Convert physical historical documents into digital format
- **Data Extraction**: Extract vital information such as names, dates, places, and relationships
- **Document Indexing**: Create searchable indexes for efficient genealogical research
- **Database Management**: Build and maintain searchable ancestry databases
- **Research Support**: Provide tools and data structures to facilitate family history research

## Smart Contracts

### genealogy-indexer

The core contract that manages:
- Document registration and metadata storage
- Vital information extraction and indexing
- Search functionality for ancestry research
- Record verification and authentication
- Research collaboration features

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/wensdolls/Genealogy-research-document-digitization-indexing.git

# Navigate to project directory
cd Genealogy-research-document-digitization-indexing

# Check contract syntax
clarinet check
```

### Testing

```bash
# Run tests
clarinet test
```

## Project Structure

```
.
├── contracts/          # Clarity smart contracts
├── tests/             # Contract test files
├── settings/          # Network configuration
└── Clarinet.toml      # Project configuration
```

## Use Cases

1. **Family Historians**: Research family ancestry through digitized historical records
2. **Genealogists**: Build comprehensive family trees with verified historical data
3. **Archives**: Digitize and index historical document collections
4. **Researchers**: Access searchable databases of historical vital records
5. **Heritage Organizations**: Preserve and make accessible historical genealogical data

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Contact

For questions and support, please open an issue in the GitHub repository.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
