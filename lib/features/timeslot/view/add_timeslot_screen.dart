import 'package:flutter/material.dart';

class AddTimeslotScreen extends StatelessWidget {
  const AddTimeslotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TimeOfDay? minTime;
    TimeOfDay? maxTime;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Timeslot')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Min Time Slot", style: TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                TextFormField(
                  decoration: const InputDecoration(
                    hintText: '--:--',
                    suffixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    // Save minTime
                  },
                ),
                const SizedBox(height: 16),
                const Text("Max Time Slot", style: TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                TextFormField(
                  decoration: const InputDecoration(
                    hintText: '--:--',
                    suffixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    // Save maxTime
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    // Save logic
                  },
                  icon: const Icon(Icons.check),
                  label: const Text("Save Time Slot"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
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
