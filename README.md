SyllabX is a transparent syllabus management system built on the Stacks blockchain using Clarity smart contracts. It enables educational institutions, instructors, and curriculum developers to publish, manage, and track educational curricula in a decentralized, transparent, and immutable manner.

## Key Features

- **Transparent Curriculum Publishing**: All syllabi are stored on-chain for full transparency
- **Decentralized Management**: No single authority controls curriculum content
- **Version Control**: Track changes and updates to curricula over time
- **Instructor Verification**: Verify instructor credentials and course ownership
- **Student Enrollment Tracking**: Transparent enrollment and completion records
- **Immutable Records**: Once published, curriculum records cannot be tampered with
- **Access Control**: Proper permission management for different user roles

## Core Functionality

### Curriculum Management
- Create and publish new curricula with detailed metadata
- Update existing curricula with version control
- Set curriculum status (draft, published, archived)
- Manage curriculum prerequisites and learning objectives

### Instructor Management
- Register verified instructors with credentials
- Associate instructors with their curricula
- Track instructor reputation and ratings

### Student Interaction
- Enroll students in specific curricula
- Track student progress and completion
- Issue completion certificates
- Manage access permissions

### Governance
- Voting mechanisms for curriculum approval
- Community-driven quality assurance
- Transparent dispute resolution

## Smart Contract Structure

The system consists of one main contract:

- **curriculum-publisher.clar**: Core contract handling all curriculum publishing and management functionality

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Stacks CLI (optional, for deployment)

### Installation

1. Clone this repository
2. Navigate to the project directory
3. Install dependencies:
   ```bash
   npm install
   ```

### Development

1. Check contract syntax:
   ```bash
   clarinet check
   ```

2. Run tests:
   ```bash
   npm test
   ```

3. Start local development environment:
   ```bash
   clarinet integrate
   ```

## Contract Functions

### Public Functions

- `publish-curriculum`: Publish a new curriculum
- `update-curriculum`: Update an existing curriculum
- `register-instructor`: Register a new instructor
- `enroll-student`: Enroll a student in a curriculum
- `mark-completion`: Mark student completion of curriculum
- `vote-approval`: Vote on curriculum approval

### Read-Only Functions

- `get-curriculum`: Retrieve curriculum details
- `get-instructor`: Get instructor information
- `get-student-enrollment`: Check student enrollment status
- `get-completion-status`: Check completion status
- `get-curriculum-stats`: Get curriculum statistics

## Data Types

The contract uses the following main data structures:

- **Curriculum**: Contains metadata, content, prerequisites, and status
- **Instructor**: Stores instructor credentials and verification status
- **Student**: Manages student enrollment and progress data
- **Completion**: Records completion certificates and timestamps

## Usage Examples

### Publishing a Curriculum

```clarity
(contract-call? .curriculum-publisher publish-curriculum
  {
    title: "Introduction to Blockchain",
    description: "A comprehensive introduction to blockchain technology",
    duration: u10,
    prerequisites: (list),
    learning-objectives: (list "Understand blockchain basics" "Learn consensus mechanisms")
  }
)
```

### Enrolling a Student

```clarity
(contract-call? .curriculum-publisher enroll-student u1 tx-sender)
```

### Marking Completion

```clarity
(contract-call? .curriculum-publisher mark-completion u1 tx-sender)
```

## Security Considerations

- All functions include proper access control mechanisms
- Input validation prevents malicious data injection
- Role-based permissions ensure only authorized actions
- Immutable records prevent tampering with historical data

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or contributions, please:
- Open an issue on GitHub
- Join our community Discord
- Review the documentation

## Roadmap

- [ ] Advanced analytics and reporting
- [ ] Integration with external credential systems
- [ ] Mobile app development
- [ ] Multi-language support
- [ ] NFT-based certificates
- [ ] Decentralized storage integration

---

Built with ❤️ for transparent education on the Stacks blockchain.