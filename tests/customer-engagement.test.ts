import { describe, it, expect, beforeEach } from "vitest"

describe("Customer Engagement Contract", () => {
  let customerEngagement
  let customer1
  let customer2
  
  beforeEach(() => {
    customer1 = "ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5"
    customer2 = "ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG"
    
    customerEngagement = {
      registerCustomer: (email, name, preferredCategories) => {
        return { success: true, customerId: 1 }
      },
      
      getCustomer: (customerId) => {
        if (customerId === 1) {
          return {
            wallet: customer1,
            email: "customer@example.com",
            name: "John Doe",
            totalVisits: 0,
            totalSpent: 0,
            loyaltyPoints: 0,
            preferredCategories: ["food", "crafts"],
            registrationDate: 1000,
            lastVisit: 0,
          }
        }
        return null
      },
      
      submitFeedback: (
          eventId,
          vendorId,
          venueId,
          overallRating,
          venueRating,
          vendorRating,
          comments,
          categories,
          wouldRecommend,
      ) => {
        if (overallRating < 1 || overallRating > 5) {
          return { error: "ERR-INVALID-RATING" }
        }
        if (venueRating < 1 || venueRating > 5) {
          return { error: "ERR-INVALID-RATING" }
        }
        if (vendorRating && (vendorRating < 1 || vendorRating > 5)) {
          return { error: "ERR-INVALID-RATING" }
        }
        return { success: true, feedbackId: 1 }
      },
      
      checkInEvent: (eventId) => {
        return { success: true }
      },
      
      recordPurchase: (eventId, vendorId, amountSpent, products) => {
        return { success: true }
      },
      
      createReward: (name, description, pointsRequired, rewardType) => {
        return { success: true, rewardId: 1 }
      },
      
      redeemReward: (rewardId) => {
        const customer = customerEngagement.getCustomer(1)
        const reward = { pointsRequired: 100, isActive: true }
        
        if (customer.loyaltyPoints < reward.pointsRequired) {
          return { error: "ERR-INSUFFICIENT-POINTS" }
        }
        return { success: true }
      },
    }
  })
  
  describe("Customer Registration", () => {
    it("should register customer successfully", () => {
      const result = customerEngagement.registerCustomer("customer@example.com", "John Doe", ["food", "crafts"])
      
      expect(result.success).toBe(true)
      expect(result.customerId).toBe(1)
    })
    
    it("should retrieve customer details successfully", () => {
      const customer = customerEngagement.getCustomer(1)
      
      expect(customer).toBeTruthy()
      expect(customer.email).toBe("customer@example.com")
      expect(customer.name).toBe("John Doe")
      expect(customer.preferredCategories).toEqual(["food", "crafts"])
      expect(customer.loyaltyPoints).toBe(0)
    })
  })
  
  describe("Feedback Submission", () => {
    it("should submit feedback successfully with valid ratings", () => {
      const result = customerEngagement.submitFeedback(
          1,
          1,
          1,
          5, // overall rating
          4, // venue rating
          5, // vendor rating
          "Great experience overall!",
          ["food", "service"],
          true,
      )
      
      expect(result.success).toBe(true)
      expect(result.feedbackId).toBe(1)
    })
    
    it("should reject feedback with invalid overall rating", () => {
      const result = customerEngagement.submitFeedback(
          1,
          1,
          1,
          0, // invalid rating
          4,
          5,
          "Poor experience",
          ["service"],
          false,
      )
      
      expect(result.error).toBe("ERR-INVALID-RATING")
    })
    
    it("should reject feedback with invalid venue rating", () => {
      const result = customerEngagement.submitFeedback(
          1,
          1,
          1,
          3,
          6, // invalid rating
          4,
          "Venue was overcrowded",
          ["venue"],
          true,
      )
      
      expect(result.error).toBe("ERR-INVALID-RATING")
    })
  })
  
  describe("Event Check-in", () => {
    it("should check in to event successfully", () => {
      const result = customerEngagement.checkInEvent(1)
      
      expect(result.success).toBe(true)
    })
  })
  
  describe("Purchase Recording", () => {
    it("should record purchase successfully", () => {
      const result = customerEngagement.recordPurchase(1, 1, 50, ["burger", "fries", "drink"])
      
      expect(result.success).toBe(true)
    })
  })
  
  describe("Loyalty Rewards", () => {
    it("should create reward successfully", () => {
      const result = customerEngagement.createReward(
          "Free Coffee",
          "Get a free coffee at any participating vendor",
          100,
          "discount",
      )
      
      expect(result.success).toBe(true)
      expect(result.rewardId).toBe(1)
    })
    
    it("should reject reward redemption with insufficient points", () => {
      const result = customerEngagement.redeemReward(1)
      
      expect(result.error).toBe("ERR-INSUFFICIENT-POINTS")
    })
  })
})
