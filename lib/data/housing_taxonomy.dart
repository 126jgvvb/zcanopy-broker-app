class HousingTaxonomy {
  // Define property types
  static List<String> getPropertyTypes() {
    return [
      "House",
      "Apartment",
      "Condominium",
      "Townhouse",
      "Villa",
      "Single Room",
      "Double Room",
      "Flat",
      "Bungalow",
      "Mansion",
      "Duplex",
      "Triplex",
      "Studio",
      "Loft",
      "Penthouse",
      "Cottage",
      "Cabin",
      "Farmhouse",
      "Ranch",
      "Mobile Home",
      "Tiny House",
      "Office Space",
      "Retail Space",
      "Warehouse",
      "Industrial Property",
      "Land",
      "Parking Space",
      "Storage Unit"
    ];
  }

  // Define features for each property type
  static Map<String, dynamic> getFeaturesForType(String type) {
    switch (type) {
      case "House":
        return {
          "bedrooms": 3,
          "bathrooms": 2,
          "kitchen": true,
          "livingRoom": true,
          "garage": true,
          "garden": true,
          "pool": false,
          "furnished": false,
        };
      case "Apartment":
        return {
          "bedrooms": 2,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "balcony": false,
          "elevator": true,
          "gym": false,
          "furnished": false,
        };
      case "Condominium":
        return {
          "bedrooms": 2,
          "bathrooms": 2,
          "kitchen": true,
          "livingRoom": true,
          "balcony": true,
          "elevator": true,
          "gym": true,
          "pool": true,
          "furnished": false,
        };
      case "Townhouse":
        return {
          "bedrooms": 3,
          "bathrooms": 2,
          "kitchen": true,
          "livingRoom": true,
          "garage": true,
          "garden": true,
          "furnished": false,
        };
      case "Villa":
        return {
          "bedrooms": 4,
          "bathrooms": 3,
          "kitchen": true,
          "livingRoom": true,
          "garage": true,
          "garden": true,
          "pool": true,
          "furnished": false,
        };
      case "Single Room":
        return {
          "bedrooms": 1,
          "bathrooms": 1,
          "kitchen": false,
          "livingRoom": false,
          "furnished": true,
        };
      case "Double Room":
        return {
          "bedrooms": 2,
          "bathrooms": 1,
          "kitchen": false,
          "livingRoom": false,
          "furnished": true,
        };
      case "Flat":
        return {
          "bedrooms": 1,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "furnished": false,
        };
      case "Bungalow":
        return {
          "bedrooms": 2,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "garden": true,
          "furnished": false,
        };
      case "Mansion":
        return {
          "bedrooms": 6,
          "bathrooms": 5,
          "kitchen": true,
          "livingRoom": true,
          "garage": true,
          "garden": true,
          "pool": true,
          "furnished": false,
        };
      case "Duplex":
        return {
          "bedrooms": 3,
          "bathrooms": 2,
          "kitchen": true,
          "livingRoom": true,
          "furnished": false,
        };
      case "Triplex":
        return {
          "bedrooms": 4,
          "bathrooms": 3,
          "kitchen": true,
          "livingRoom": true,
          "furnished": false,
        };
      case "Studio":
        return {
          "bedrooms": 0,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "furnished": true,
        };
      case "Loft":
        return {
          "bedrooms": 1,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "furnished": false,
        };
      case "Penthouse":
        return {
          "bedrooms": 3,
          "bathrooms": 2,
          "kitchen": true,
          "livingRoom": true,
          "balcony": true,
          "furnished": false,
        };
      case "Cottage":
        return {
          "bedrooms": 2,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "garden": true,
          "furnished": false,
        };
      case "Cabin":
        return {
          "bedrooms": 1,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "furnished": false,
        };
      case "Farmhouse":
        return {
          "bedrooms": 4,
          "bathrooms": 2,
          "kitchen": true,
          "livingRoom": true,
          "garden": true,
          "farmLand": true,
          "furnished": false,
        };
      case "Ranch":
        return {
          "bedrooms": 3,
          "bathrooms": 2,
          "kitchen": true,
          "livingRoom": true,
          "garden": true,
          "furnished": false,
        };
      case "Mobile Home":
        return {
          "bedrooms": 2,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "furnished": false,
        };
      case "Tiny House":
        return {
          "bedrooms": 1,
          "bathrooms": 1,
          "kitchen": true,
          "livingRoom": true,
          "furnished": false,
        };
      case "Office Space":
        return {
          "rooms": 1,
          "bathrooms": 1,
          "kitchen": false,
          "reception": true,
          "meetingRooms": 0,
          "parking": false,
        };
      case "Retail Space":
        return {
          "rooms": 1,
          "bathrooms": 1,
          "kitchen": false,
          "displayWindows": true,
          "storage": true,
          "parking": false,
        };
      case "Warehouse":
        return {
          "rooms": 1,
          "bathrooms": 1,
          "loadingDock": true,
          "storage": true,
          "officeSpace": false,
        };
      case "Industrial Property":
        return {
          "rooms": 1,
          "bathrooms": 1,
          "loadingDock": true,
          "storage": true,
          "officeSpace": true,
        };
      case "Land":
        return {
          "area": "1000 sqft",
          "utilities": false,
          "zoning": "residential",
        };
      case "Parking Space":
        return {
          "covered": false,
          "security": false,
        };
      case "Storage Unit":
        return {
          "size": "10x10",
          "climateControl": false,
          "security": true,
        };
      default:
        return {
          "bedrooms": 0,
          "bathrooms": 0,
          "kitchen": false,
          "livingRoom": false,
        };
    }
  }
}
