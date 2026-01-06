# Swagger API Integration Guide

## How API Response Structures Are Extracted from Swagger

### Process Overview

1. **Fetch Swagger JSON**
   - Swagger documentation is available at: `https://qaayar24gold.consulttechies.com/swagger/v1/swagger.json`
   - This JSON contains complete API definitions including:
     - Endpoint paths and methods
     - Request/Response schemas
     - Data types and constraints

2. **Extract Endpoint Information**
   ```json
   {
     "/api/app/ShoppingCart/GetCart": {
       "get": {
         "summary": "Get shopping cart",
         "responses": {
           "200": {
             "content": {
               "application/json": {
                 "schema": {
                   "$ref": "#/components/schemas/CartDto"
                 }
               }
             }
           }
         }
       }
     }
   }
   ```

3. **Resolve Schema References**
   - The `$ref` points to a schema definition in `components/schemas`
   - Example: `#/components/schemas/CartDto` → `swagger.components.schemas.CartDto`

4. **Map Schema to Dart Model**
   - Each property in the Swagger schema becomes a field in the Dart model
   - Type mapping:
     - `string` → `String` (or `String?` if nullable)
     - `integer` → `int`
     - `number` → `double`
     - `boolean` → `bool`
     - `array` → `List<T>`
     - `object` → Custom class

### Example: CartDto Integration

#### Swagger Schema (from `/tmp/swagger.json`):
```json
{
  "CartDto": {
    "type": "object",
    "properties": {
      "items": {
        "type": "array",
        "items": {
          "$ref": "#/components/schemas/CartItemDto"
        },
        "nullable": true
      },
      "subTotal": {
        "type": "string",
        "nullable": true
      },
      "subTotalValue": {
        "type": "number",
        "format": "double"
      },
      "orderTotal": {
        "type": "string",
        "nullable": true
      },
      "orderTotalValue": {
        "type": "number",
        "format": "double"
      },
      "totalProducts": {
        "type": "integer",
        "format": "int32"
      },
      "isEditable": {
        "type": "boolean"
      },
      "warnings": {
        "type": "array",
        "items": {
          "type": "string"
        },
        "nullable": true
      },
      "minOrderSubtotalWarning": {
        "type": "string",
        "nullable": true
      }
    }
  }
}
```

#### Dart Model (from `cart_models.dart`):
```dart
class CartDto {
  const CartDto({
    required this.items,              // List<CartItemModel>? from Swagger
    required this.subTotal,           // String? from Swagger
    required this.subTotalValue,      // double from Swagger
    required this.orderTotal,         // String? from Swagger
    required this.orderTotalValue,    // double from Swagger
    required this.totalProducts,      // int from Swagger
    required this.isEditable,         // bool from Swagger
    required this.warnings,           // List<String>? from Swagger
    this.minOrderSubtotalWarning,     // String? from Swagger
  });

  final List<CartItemModel> items;
  final String subTotal;
  final double subTotalValue;
  // ... etc
}
```

### Verification Process

1. **Check Property Names**
   - Swagger uses camelCase: `subTotal`, `orderTotal`
   - API may return PascalCase: `SubTotal`, `OrderTotal`
   - Models handle both: `json['SubTotal'] ?? json['subTotal']`

2. **Check Data Types**
   - Swagger: `"type": "number", "format": "double"` → Dart: `double`
   - Swagger: `"type": "integer", "format": "int32"` → Dart: `int`
   - Swagger: `"nullable": true` → Dart: `String?` (nullable)

3. **Check Nested Objects**
   - Swagger: `"$ref": "#/components/schemas/CartItemDto"`
   - Dart: Create separate `CartItemModel` class
   - Recursively parse nested structures

### Tools Used

1. **Python Scripts** to extract Swagger schemas:
   ```python
   import json
   data = json.load(open('/tmp/swagger.json'))
   schema = data['components']['schemas']['CartDto']
   ```

2. **Grep/Pattern Matching** to find all endpoints:
   ```bash
   grep -o '"/api/app/[^"]*"' swagger.json
   ```

3. **Manual Verification** by comparing:
   - Swagger schema properties
   - Dart model fields
   - JSON parsing logic in `fromJson()` methods

### Key Files

- **Swagger Source**: `/tmp/swagger.json` (fetched from API)
- **Model Files**: `lib/features/*/model/*_models.dart`
- **Repository Files**: `lib/features/*/repository/*_repository.dart`
- **API Endpoints**: `lib/core/network/api_endpoints.dart`

### Best Practices

1. **Always check Swagger first** before creating models
2. **Handle both naming conventions** (PascalCase and camelCase)
3. **Make nullable fields optional** if `nullable: true` in Swagger
4. **Use helper functions** for type conversion (`_int()`, `_double()`, `_bool()`)
5. **Test with actual API responses** to verify parsing works

### Example: Complete Integration Flow

```
Swagger JSON
    ↓
Extract Schema (CartDto)
    ↓
Create Dart Model (cart_models.dart)
    ↓
Create Repository Method (cart_repository.dart)
    ↓
Add Endpoint (api_endpoints.dart)
    ↓
Integrate in Controller (cart_controller.dart)
    ↓
Use in UI (cart_screen.dart)
```

This ensures 100% accuracy with the actual API response structure!

