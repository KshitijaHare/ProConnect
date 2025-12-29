import 'package:flutter/material.dart';

import 'package:procopy/features/transport%20dashboard/trans_profile_page.dart'; // or your next page

class TransporterTermsConditionsPage extends StatefulWidget {
  const TransporterTermsConditionsPage({super.key});

  @override
  State<TransporterTermsConditionsPage> createState() =>
      _TransporterTermsConditionsPageState();
}

class _TransporterTermsConditionsPageState
    extends State<TransporterTermsConditionsPage> {
  bool _isAgreed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transporter Terms & Conditions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: Container(
        color: Colors.grey[100],
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Scrollable Terms Section
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SectionTitle('1. Introduction'),
                    SectionText(
                      'These Terms and Conditions govern your participation as a Transporter on the ProConnect platform. '
                      'By registering, you agree to comply with all the terms mentioned below.',
                    ),

                    SectionTitle('2. Registration & Account'),
                    SectionText(
                      '• Provide accurate personal, vehicle, and license details.\n'
                      '• Upload valid documents (License, RC, Insurance).\n'
                      '• Only one account is permitted per transporter.\n'
                      '• The company reserves the right to verify or reject incomplete details.',
                    ),

                    SectionTitle('3. Service Obligations'),
                    SectionText(
                      '• Deliver goods safely, on time, and in proper condition.\n'
                      '• Follow all traffic and safety laws.\n'
                      '• Do not subcontract delivery to third parties.\n'
                      '• Update delivery status regularly in the app.',
                    ),

                    SectionTitle('4. Payments & Charges'),
                    SectionText(
                      '• Payments are made after successful delivery.\n'
                      '• Platform commission or service fee may apply.\n'
                      '• Transporter is responsible for taxes, fuel, or maintenance costs.\n'
                      '• No cash transactions are allowed unless stated.',
                    ),

                    SectionTitle('5. Cancellation & Penalties'),
                    SectionText(
                      '• Orders can be cancelled before pickup only.\n'
                      '• Penalties may apply for no-shows, delays, or damages.\n'
                      '• Repeated violations may result in suspension.',
                    ),

                    SectionTitle('6. Liability & Insurance'),
                    SectionText(
                      '• You are responsible for goods during transit.\n'
                      '• Report any loss, theft, or accident immediately.\n'
                      '• The platform is not liable for damages unless stated.',
                    ),

                    SectionTitle('7. Conduct & Compliance'),
                    SectionText(
                      '• Maintain professionalism with customers.\n'
                      '• No illegal, abusive, or fraudulent activity.\n'
                      '• Do not share or misuse customer data.',
                    ),

                    SectionTitle('8. Confidentiality'),
                    SectionText(
                      'All customer and platform data must be kept confidential. '
                      'Disclosure of information is strictly prohibited.',
                    ),

                    SectionTitle('9. Data Usage & Privacy'),
                    SectionText(
                      '• The platform may collect your location, contact, and payment data.\n'
                      '• Data is securely stored and used only for delivery operations.',
                    ),

                    SectionTitle('10. Suspension or Termination'),
                    SectionText(
                      'Your account may be suspended or terminated for fraud, repeated complaints, or policy violations.',
                    ),

                    SectionTitle('11. Dispute Resolution'),
                    SectionText(
                      'In case of disputes, contact our support team. '
                      'Matters will be resolved through mediation before legal action.',
                    ),

                    SectionTitle('12. Modification of Terms'),
                    SectionText(
                      'The company reserves the right to update these terms anytime. '
                      'Transporters will be notified of major changes.',
                    ),

                    SectionTitle('13. Acceptance'),
                    SectionText(
                      'By clicking “I Agree”, you confirm that you have read and understood these Terms and Conditions '
                      'and agree to be bound by them.',
                    ),

                    SizedBox(height: 20),
                    Center(
                      child: Text(
                        '© 2025 ProConnect Platform',
                        style: TextStyle(
                            fontStyle: FontStyle.italic, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ✅ Checkbox Section
            Row(
              children: [
                Checkbox(
                  value: _isAgreed,
                  activeColor: Colors.blueAccent,
                  onChanged: (value) {
                    setState(() {
                      _isAgreed = value ?? false;
                    });
                  },
                ),
                const Expanded(
                  child: Text(
                    'I have read and agree to the Terms and Conditions.',
                    style: TextStyle(fontSize: 15),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // 🚀 Continue Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isAgreed ? Colors.blueAccent : Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _isAgreed
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const TransporterProfilePage(),
                          ),
                        );
                      }
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Please agree to the terms before continuing.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                child: const Text(
                  'Continue',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class SectionText extends StatelessWidget {
  final String text;
  const SectionText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
    );
  }
}