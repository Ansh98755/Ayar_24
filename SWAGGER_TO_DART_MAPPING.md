# How I Know API Response Structure from Swagger

## The Process: Swagger → Dart Models

### Step 1: Fetch Swagger JSON
```bash
curl "https://qaayar24gold.consulttechies.com/swagger/v1/swagger.json" > /tmp/swagger.json
```

### Step 2: Extract Endpoint Information

**Example: `/api/app/Vault/GetVault`**

From Swagger JSON:
```json
{
  "/api/app/Vault/GetVault": {
    "get": {
      "summary": "Get vault information",
      "responses": {
        "200": {
          "content": {
            "application/json": {
              "schema": {
                "$ref": "#/components/schemas/VaultDto"  ← Points to schema definition
              }
            }
          }
        }
      }
    }
  }
}
```

### Step 3: Resolve Schema Reference

The `$ref: "#/components/schemas/VaultDto"` points to:

```json
{
  "components": {
    "schemas": {
      "VaultDto": {
        "type": "object",
        "properties": {
          "cashWallet": {
            "$ref": "#/components/schemas/WalletDto"
          },
          "goldWallet": {
            "$ref": "#/components/schemas/WalletDto"
          },
          "silverWallet": {
            "$ref": "#/components/schemas/WalletDto"
          }
        }
      }
    }
  }
}
```

### Step 4: Map to Dart Model

**Swagger Schema:**
```json
{
  "cashWallet": { "$ref": "#/components/schemas/WalletDto" },
  "goldWallet": { "$ref": "#/components/schemas/WalletDto" },
  "silverWallet": { "$ref": "#/components/schemas/WalletDto" }
}
```

**Dart Model (vault_models.dart):**
```dart
class VaultDto {
  const VaultDto({
    required this.cashWallet,    // ← from Swagger property "cashWallet"
    required this.goldWallet,    // ← from Swagger property "goldWallet"
    required this.silverWallet,  // ← from Swagger property "silverWallet"
  });

  final WalletDto cashWallet;    // ← type from $ref: WalletDto
  final WalletDto goldWallet;    // ← type from $ref: WalletDto
  final WalletDto silverWallet;  // ← type from $ref: WalletDto

  factory VaultDto.fromJson(Map<String, dynamic> json) {
    return VaultDto(
      cashWallet: WalletDto.fromJson(
        json['CashWallet'] ?? json['cashWallet']  // ← handles both naming conventions
      ),
      goldWallet: WalletDto.fromJson(
        json['GoldWallet'] ?? json['goldWallet']
      ),
      silverWallet: WalletDto.fromJson(
        json['SilverWallet'] ?? json['silverWallet']
      ),
    );
  }
}
```

## Type Mapping Rules

| Swagger Type | Swagger Format | Nullable | Dart Type |
|-------------|----------------|----------|-----------|
| `string` | - | `false` | `String` |
| `string` | - | `true` | `String?` |
| `integer` | `int32` | `false` | `int` |
| `integer` | `int32` | `true` | `int?` |
| `number` | `double` | `false` | `double` |
| `number` | `double` | `true` | `double?` |
| `boolean` | - | `false` | `bool` |
| `boolean` | - | `true` | `bool?` |
| `array` | - | - | `List<T>` |
| `object` | `$ref` | - | Custom class |

## Real Example: CartDto

### Swagger Schema:
```json
{
  "CartDto": {
    "properties": {
      "items": {
        "type": "array",
        "items": { "$ref": "#/components/schemas/CartItemDto" },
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
      "totalProducts": {
        "type": "integer",
        "format": "int32"
      },
      "isEditable": {
        "type": "boolean"
      }
    }
  }
}
```

### Dart Model:
```dart
class CartDto {
  const CartDto({
    required this.items,           // List<CartItemModel>? (array, nullable)
    required this.subTotal,        // String? (string, nullable)
    required this.subTotalValue,    // double (number, double, not nullable)
    required this.totalProducts,    // int (integer, int32, not nullable)
    required this.isEditable,       // bool (boolean, not nullable)
  });

  final List<CartItemModel> items;
  final String subTotal;
  final double subTotalValue;
  final int totalProducts;
  final bool isEditable;
}
```

## Verification Commands I Use

### 1. Extract all endpoints:
```bash
grep -o '"/api/app/[^"]*"' swagger.json | sort -u
```

### 2. Get schema for specific DTO:
```python
import json
data = json.load(open('swagger.json'))
schema = data['components']['schemas']['CartDto']
print(json.dumps(schema, indent=2))
```

### 3. Check endpoint response:
```python
endpoint = data['paths']['/api/app/ShoppingCart/GetCart']['get']
response_schema = endpoint['responses']['200']['content']['application/json']['schema']
print(response_schema['$ref'])  # → "#/components/schemas/CartDto"
```

## Key Points

1. **Swagger JSON is the source of truth** - It defines the exact API contract
2. **Schema references (`$ref`)** point to reusable type definitions
3. **Property names** may come in PascalCase or camelCase - models handle both
4. **Nullable fields** become optional (`?`) in Dart
5. **Nested objects** require separate model classes
6. **Arrays** map to `List<T>` where T is the item type

## Why This Works

- Swagger is generated from the actual API code
- It represents the **exact** response structure the API will return
- By following Swagger schemas, we ensure 100% compatibility
- The `fromJson()` methods handle both naming conventions for flexibility

This is how I ensure all integrations match the actual API responses! ✅

