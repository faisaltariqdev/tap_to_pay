# NFC Card Detection with Stripe Integration Guide

This guide explains how to integrate real NFC card detection with Stripe payment processing in your Flutter application.

## Overview

The application now supports:
- ✅ Real NFC card data extraction
- ✅ Stripe payment method creation from NFC data
- ✅ Secure payment processing with real card information
- ✅ Fallback to test cards when real data is unavailable

## Key Components

### 1. NFC Service (`lib/shared/services/nfc_service.dart`)

The NFC service has been updated to properly extract real card data from NFC tags:

```dart
// Set NFC mode to real for actual card detection
_nfcService.setMode(NfcMode.real);

// Start NFC scanning
await _nfcService.startSession();

// Listen for real card data
_nfcService.realCardStream.listen((realCardData) {
  if (realCardData != null) {
    print('Real card detected: ${realCardData['cardNumber']}');
    print('Card type: ${realCardData['cardType']}');
    print('Card holder: ${realCardData['cardHolderName']}');
  }
});
```

### 2. Stripe Payment Method Service (`lib/shared/services/stripe_payment_method_service.dart`)

New service for creating Stripe payment methods from NFC data:

```dart
// Create payment method from NFC data
final paymentMethod = await StripePaymentMethodService.to.createPaymentMethodFromNfcData(
  nfcCardData: realCardData,
);

// Process payment with NFC data
final paymentIntent = await StripePaymentMethodService.to.processPaymentWithNfcData(
  amount: 1000, // Amount in cents
  currency: 'usd',
  nfcCardData: realCardData,
  metadata: {
    'payment_method': 'nfc_real_card',
    'card_type': realCardData['cardType'],
  },
);
```

### 3. Payment Controller Updates

The payment controller now automatically detects and uses real card data:

```dart
// The controller automatically detects real card data
// and processes payments accordingly
await paymentController.startNfcScanning();

// Real card data is automatically captured and used for payment
```

## How It Works

### 1. NFC Card Detection Flow

```mermaid
graph TD
    A[Start NFC Scanning] --> B[Card Detected]
    B --> C[Extract Real Card Data]
    C --> D{Real Data Available?}
    D -->|Yes| E[Use Real Card Data]
    D -->|No| F[Use Test Card Data]
    E --> G[Create Stripe Payment Method]
    F --> G
    G --> H[Process Payment]
    H --> I[Payment Complete]
```

### 2. Real Card Data Structure

When a real NFC card is detected, the following data structure is created:

```dart
{
  'id': 'real_card_1234567890',
  'isRealCard': true,
  'scanTime': '2024-01-15T10:30:00.000Z',
  'cardNumber': '**** **** **** 1234',
  'cardHolderName': 'John Doe',
  'expiryDate': '12/25',
  'cardType': 'visa',
  'cardIdentifier': '1234567890123456',
  'technologies': ['ISO14443 Type A', 'Mifare Classic'],
  'rawData': { /* Raw NFC tag data */ }
}
```

### 3. Payment Processing with Real Cards

The payment controller automatically:

1. **Detects Real Card**: Checks if real NFC data is available
2. **Creates Payment Method**: Uses real card data to create Stripe payment method
3. **Processes Payment**: Creates payment intent with real card information
4. **Tracks Metadata**: Includes real card details in payment metadata

## Usage Examples

### Example 1: Basic NFC Payment Processing

```dart
// In your payment screen
class PaymentScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentController>(
      builder: (controller) {
        return Column(
          children: [
            // Display real card info if available
            if (controller.scannedRealCard.value != null)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Real Card Detected:'),
                      Text('Type: ${controller.realCardDetails['Card Type']}'),
                      Text('Number: ${controller.realCardDetails['Card Number']}'),
                      Text('Holder: ${controller.realCardDetails['Card Holder']}'),
                    ],
                  ),
                ),
              ),
            
            // Start NFC scanning
            ElevatedButton(
              onPressed: () => controller.startNfcScanning(),
              child: Text('Start NFC Payment'),
            ),
          ],
        );
      },
    );
  }
}
```

### Example 2: Using Stripe Payment Method Service Directly

```dart
// Direct usage of Stripe payment method service
class DirectPaymentExample {
  Future<void> processPaymentWithRealCard() async {
    try {
      // Get real card data from NFC service
      final nfcService = Get.find<NfcService>();
      final realCardData = nfcService.realCardData.value;
      
      if (realCardData != null) {
        // Create payment method
        final paymentMethod = await StripePaymentMethodService.to
            .createPaymentMethodFromNfcData(nfcCardData: realCardData);
        
        // Process payment
        final paymentIntent = await StripePaymentMethodService.to
            .processPaymentWithNfcData(
          amount: 1000, // $10.00 in cents
          currency: 'usd',
          nfcCardData: realCardData,
        );
        
        print('Payment successful: ${paymentIntent.id}');
      }
    } catch (e) {
      print('Payment failed: $e');
    }
  }
}
```

## Security Considerations

### 1. Card Data Handling

- **Never store full card numbers**: Only masked versions are stored
- **Secure transmission**: All card data is transmitted securely to Stripe
- **PCI Compliance**: Stripe handles PCI compliance requirements

### 2. NFC Data Extraction

- **Limited data access**: Only necessary card information is extracted
- **No sensitive data**: CVV and full card numbers are not extracted from NFC
- **Fallback mechanism**: Test cards are used when real data extraction fails

### 3. Payment Processing

- **Tokenization**: Card data is tokenized by Stripe
- **Encryption**: All payment data is encrypted in transit
- **Audit trail**: All payments are logged with metadata

## Testing

### 1. Test Mode

For development and testing, the app can be set to test mode:

```dart
// Set NFC service to test mode
_nfcService.setMode(NfcMode.test);

// This will use test card data instead of real NFC data
```

### 2. Demo Mode

For presentations and demos:

```dart
// Set NFC service to demo mode
_nfcService.setMode(NfcMode.demo);

// This will use demo card data
```

### 3. Real Mode

For production with actual NFC cards:

```dart
// Set NFC service to real mode
_nfcService.setMode(NfcMode.real);

// This will extract and use real card data
```

## Troubleshooting

### Common Issues

1. **NFC Not Detecting Cards**
   - Ensure NFC is enabled on the device
   - Check if the card supports NFC
   - Try different card positions

2. **Real Card Data Not Extracted**
   - Check NFC service mode (should be `NfcMode.real`)
   - Verify card compatibility
   - Check console logs for extraction errors

3. **Payment Processing Fails**
   - Verify Stripe configuration
   - Check network connectivity
   - Ensure valid card data is extracted

### Debug Information

Enable debug logging to see detailed information:

```dart
// The services automatically log detailed information
// Check console output for:
// - NFC card detection status
// - Real card data extraction
// - Stripe payment method creation
// - Payment processing results
```

## Production Deployment

### 1. Stripe Configuration

Update your Stripe keys for production:

```dart
// In lib/core/constants/payment_constants.dart
class PaymentConstants {
  // Replace with your production keys
  static const String stripePublishableKey = 'pk_live_...';
  static const String stripeSecretKey = 'sk_live_...';
}
```

### 2. NFC Permissions

Ensure proper NFC permissions in your Android manifest:

```xml
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="true" />
```

### 3. Security Review

Before production deployment:

- [ ] Review card data handling
- [ ] Verify Stripe integration
- [ ] Test with real NFC cards
- [ ] Validate payment processing
- [ ] Check security compliance

## Conclusion

The integration now provides a complete solution for NFC card detection with Stripe payment processing. The system automatically detects real cards, extracts necessary information, and processes payments securely through Stripe.

For any issues or questions, refer to the console logs which provide detailed information about the NFC detection and payment processing flow.
