# Pop-up Retail Space Management System

A comprehensive blockchain-based system for managing pop-up retail spaces, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides end-to-end management for pop-up retail operations, including venue booking, vendor coordination, sales tracking, and customer engagement. All operations are secured and transparent through smart contracts.

## Core Features

### 1. Venue Management (`venue-manager.clar`)
- Register and manage retail venues
- Set availability schedules and pricing
- Handle venue bookings and reservations
- Track venue utilization and revenue

### 2. Vendor Management (`vendor-manager.clar`)
- Vendor registration and profile management
- Application process for pop-up events
- Vendor selection and approval workflow
- Performance tracking and ratings

### 3. Event Coordination (`event-coordinator.clar`)
- Create and manage pop-up events
- Coordinate setup and breakdown schedules
- Assign vendors to specific time slots
- Track event status and completion

### 4. Sales Tracking (`sales-tracker.clar`)
- Record individual sales transactions
- Calculate revenue sharing between venues and vendors
- Generate sales reports and analytics
- Handle payment distributions

### 5. Customer Engagement (`customer-engagement.clar`)
- Collect customer feedback and reviews
- Track customer visits and preferences
- Manage loyalty programs and rewards
- Generate customer insights

## Contract Architecture

Each contract is designed to be independent with no cross-contract calls, ensuring maximum security and simplicity. Data is managed through maps and variables within each contract.

## Key Data Structures

- **Venues**: Location details, pricing, availability
- **Vendors**: Profile information, ratings, transaction history
- **Events**: Event details, schedules, participant lists
- **Sales**: Transaction records, revenue calculations
- **Feedback**: Customer reviews and engagement metrics

## Getting Started

1. Deploy contracts to Stacks testnet/mainnet
2. Initialize system parameters
3. Register venues and vendors
4. Create and manage pop-up events
5. Track sales and collect feedback

## Testing

The system includes comprehensive tests using Vitest to ensure all functionality works correctly across different scenarios.

## Revenue Model

The system supports flexible revenue sharing models:
- Fixed venue rental fees
- Percentage-based revenue sharing
- Hybrid models combining fixed and percentage fees
- Dynamic pricing based on demand and performance
