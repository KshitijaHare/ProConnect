import 'package:flutter/material.dart';

class ProConnectAboutUsPage extends StatelessWidget {
  const ProConnectAboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3E7),
      appBar: AppBar(
        backgroundColor: Colors.white70,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.cyan),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'ProConnect',
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 26,
            color: Colors.cyan,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      // ✅ Body
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ✅ Mentor Section
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: [
                  const Text(
                    "Our Mentor",
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 60,
                          backgroundImage: NetworkImage(
                            "https://www.core2web.in/assets/images/landing/ShashiSir.png",
                          ),
                        ),

                        const SizedBox(height: 15),
                        const Text(
                          "Shashi Sir",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.cyan,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Our Main Mentor & Guide",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Shashi Sir, our respected teacher and mentor, has been the guiding force behind our project ProConnect. "
                          "His continuous support, technical insights, and motivation helped us develop a complete e-commerce ecosystem integrating supply chain and customer platforms.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, height: 1.4),
                        ),
                      ],
                    ),
                  ),

                  // ✅ Supporting Mentors
                  const SizedBox(height: 30),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: const [
                        Text(
                          "Our Supporting Mentors",
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.cyan,
                          ),
                        ),
                        SizedBox(height: 20),

                        // 🧑‍🏫 Mentor Grid with one-line descriptions
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            _MentorCard(
                              name: "Akshay Sir",
                              description:
                                  "Guided us in UI/UX design and project structure.",
                            ),
                            _MentorCard(
                              name: "Prajwal Dada",
                              description:
                                  "Helped us with backend logic and database integration.",
                            ),
                            _MentorCard(
                              name: "Rahul Dada",
                              description:
                                  "Assisted in debugging and optimizing Flutter code.",
                            ),
                            _MentorCard(
                              name: "Manasi Jadhav",
                              description:
                                  "Provided creative ideas and coordinated project modules.",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ✅ About Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  const Text(
                    "About Our Project - ProConnect",
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 30,
                    runSpacing: 30,
                    children: [
                      _buildInfoCard(
                        title: "Our Vision",
                        text:
                            "ProConnect revolutionizes the supply chain — bridging Company, Agency, Wholesaler, and Customer under one digital platform.",
                      ),
                      _buildInfoCard(
                        title: "Our Mission",
                        text:
                            "We aim to enhance transparency, efficiency, and trust across every commerce level using data-driven insights and smart technology.",
                      ),
                      _buildInfoCard(
                        title: "Our Core Values",
                        text:
                            "Collaboration, innovation, and empowerment define ProConnect — uniting supply chains with smart logistics and competitive pricing.",
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ✅ Project Highlights
            Container(
              color: const Color(0xFFFDFBF7),
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  const Text(
                    "Project Highlights",
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(height: 25),
                  _buildInfoCard(
                    title: "Supply Chain Management",
                    text:
                        "ProConnect connects Company → Agency → Wholesaler → Customer, allowing real-time tracking, order management, and analytics.",
                  ),
                  const SizedBox(height: 20),
                  _buildInfoCard(
                    title: "Price Comparison Platform",
                    text:
                        "Our customer module features a multi-platform Price Comparison that compares prices across Amazon, Flipkart, and others.",
                  ),
                ],
              ),
            ),

            // ✅ Team Section
            Container(
              color: const Color(0xFFF8F9FA),
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: const [
                  Text(
                    "Meet Our Team",
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  SizedBox(height: 30),
                  _TeamMember(name: "Vighnesh More"),
                  SizedBox(height: 12),
                  _TeamMember(name: "Vikrant More"),
                  SizedBox(height: 12),
                  _TeamMember(name: "Vaibhavi Borade"),
                  SizedBox(height: 12),
                  _TeamMember(name: "Kshitija Hare"),
                ],
              ),
            ),

            // ✅ Footer
            Container(
              color: Colors.cyan,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 40),
              child: Column(
                children: const [
                  Text(
                    "ProConnect E-Commerce",
                    style: TextStyle(
                      color: Color(0xFFF5E0C3),
                      fontSize: 22,
                      fontFamily: 'PlayfairDisplay',
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Connecting Supply Chains & Empowering Smart Commerce",
                    style: TextStyle(color: Color(0xFFF5E0C3), fontSize: 14),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "© 2025 ProConnect. All Rights Reserved.",
                    style: TextStyle(color: Color(0xFFF5E0C3), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Info Card Widget
  static Widget _buildInfoCard({required String title, required String text}) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.cyan,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ Mentor Card with Description
class _MentorCard extends StatelessWidget {
  final String name;
  final String description;

  const _MentorCard({required this.name, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.cyan,
            child: Icon(Icons.person, size: 45, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.cyan,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ Team Member Card
class _TeamMember extends StatelessWidget {
  final String name;
  const _TeamMember({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8D1A7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: Colors.cyan,
            child: Icon(Icons.person, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.cyan,
            ),
          ),
        ],
      ),
    );
  }
}
