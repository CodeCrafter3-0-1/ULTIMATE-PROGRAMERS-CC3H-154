import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(FakeNewsApp());
}

class FakeNewsApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fake News Detector',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController controller = TextEditingController();
  String result = "";

  // 🔥 DATABASE (USP)
  List<Map<String, String>> database = [
    {
      "headline": "5g towers spread coronavirus",
      "status": "Fake",
      "source": "WHO",
      "reason": "No scientific evidence"
    },
    {
      "headline": "miracle cure for cancer found",
      "status": "Fake",
      "source": "Medical Research",
      "reason": "No proven cure exists"
    },
    {
      "headline": "government launches new education policy",
      "status": "Real",
      "source": "Official News",
      "reason": "Verified by government"
    },
  ];

  String checkDatabase(String input) {
    input = input.toLowerCase();

    for (var item in database) {
      if (input.contains(item["headline"]!)) {
        return "📌 VERIFIED ${item["status"]}\n\n"
            "Source: ${item["source"]}\n"
            "Reason: ${item["reason"]}";
      }
    }
    return "NOT_FOUND";
  }

  void checkNews() {
    String text = controller.text.toLowerCase();

    if (text.isEmpty) {
      setState(() {
        result = "⚠️ Please enter news text";
      });
      return;
    }

    String dbResult = checkDatabase(text);
    if (dbResult != "NOT_FOUND") {
      setState(() {
        result = dbResult;
      });
      return;
    }

    int score = 0;
    List<String> reasons = [];

    if (text.contains("miracle") || text.contains("100%")) {
      score += 2;
      reasons.add("Unrealistic claim");
    }

    if (text.contains("shocking") || text.contains("breaking")) {
      score += 1;
      reasons.add("Sensational language");
    }

    if (text.contains("!!!")) {
      score += 1;
      reasons.add("Excessive punctuation");
    }

    if (text.length < 10) {
      score += 1;
      reasons.add("Too short to verify");
    }

    String label;
    int confidence;

    if (score >= 3) {
      label = "❌ Fake News";
      confidence = 80;
    } else if (score == 2) {
      label = "⚠️ Suspicious";
      confidence = 60;
    } else {
      label = "✅ Likely Real";
      confidence = 90;
    }

    String explanation = "";
    if (score >= 3) {
      explanation =
          "This news uses exaggerated or emotional claims, common in fake news.";
    } else if (score == 2) {
      explanation =
          "Some elements look suspicious and require verification.";
    } else {
      explanation =
          "Content appears neutral and does not match fake patterns.";
    }

    setState(() {
      result =
          "$label\nConfidence: $confidence%\n\n🔍 Analysis:\n- ${reasons.join("\n- ")}\n\n🧠 Explanation:\n$explanation";
    });
  }

  void clearText() {
    controller.clear();
    setState(() {
      result = "";
    });
  }

  // ✅ FIXED BUILD METHOD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  "Fake News Detective 🔍",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "AI + Verified Database",
                  style: TextStyle(color: Colors.white70),
                ),

                SizedBox(height: 25),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Enter news headline...",
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(20),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: checkNews,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.deepPurple,
                        ),
                        child: Text("Analyze"),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => DashboardScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                        ),
                        child: Text("Dashboard"),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),

                TextButton(
                  onPressed: clearText,
                  child: Text("Clear",
                      style: TextStyle(color: Colors.white)),
                ),

                SizedBox(height: 20),

                if (result.isNotEmpty)
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: SingleChildScrollView(
                        child:
                            Text(result, style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// DASHBOARD (unchanged)
class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("📊 Dashboard")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text("📈 Fake News Trend",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 200, child: LineChart(LineChartData(lineBarsData: [LineChartBarData(spots: [FlSpot(0, 20), FlSpot(1, 40), FlSpot(2, 60), FlSpot(3, 80), FlSpot(4, 95)], isCurved: true, barWidth: 4)]))),
            SizedBox(height: 30),
            Text("🌍 Sources of Fake News",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 200, child: PieChart(PieChartData(sections: [PieChartSectionData(value: 40, title: "Social"), PieChartSectionData(value: 30, title: "News"), PieChartSectionData(value: 20, title: "Apps"), PieChartSectionData(value: 10, title: "Other")]))),
          ],
        ),
      ),
    );
  }
}