import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class DeterrenceScreen extends StatefulWidget {
  const DeterrenceScreen({Key? key}) : super(key: key);

  @override
  State<DeterrenceScreen> createState() => _DeterrenceScreenState();
}

class _DeterrenceScreenState extends State<DeterrenceScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  int _selectedSoundIndex = 0;

  final List<Map<String, dynamic>> _soundFiles = [
    {
      'name': 'WEAPON_Aphid_Stressor_5kHz.wav',
      'title': 'Aphid Stressor',
      'subtitle': '5kHz High-Frequency Pulse',
      'icon': Icons.pest_control,
      'color': Color(0xFFFF6B35),
    },
    {
      'name': 'WEAPON_StinkBug_Jammer_100Hz.wav',
      'title': 'Vibration Jammer',
      'subtitle': '100Hz Substrate-Borne Vibration',
      'icon': Icons.vibration,
      'color': Color(0xFF8B4513),
    },
    {
      'name': 'DEMO_Bat_Mimic_Audible.wav',
      'title': 'Bat Mimic (Demo)',
      'subtitle': 'Audible Predator Simulation',
      'icon': Icons.surround_sound,
      'color': Color(0xFF607D8B),
    },
  ];

  @override
  void initState() {
    super.initState();
    // Configure global audio context for Android
    AudioPlayer.global.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    try {
      if (_isPlaying) {
        // Stop playing
        print('Stopping audio...');
        await _player.stop();
        setState(() => _isPlaying = false);
        print('Audio stopped');
      } else {
        // Start playing the selected sound on loop
        final fileName = _soundFiles[_selectedSoundIndex]['name'];
        print('Starting to play: $fileName');
        
        await _player.setReleaseMode(ReleaseMode.loop);
        print('Release mode set to loop');
        
        await _player.play(AssetSource('sounds/$fileName'));
        print('Play command sent');
        
        setState(() => _isPlaying = true);
        print('State updated to playing');
      }
    } catch (e, stackTrace) {
      print('ERROR playing audio: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(Icons.shield, color: Colors.blueGrey[300], size: 28),
            const SizedBox(width: 10),
            const Text(
              'Active Deterrence',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Control Panel
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1E1E1E),
                  const Color(0xFF2C2C2C),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isPlaying ? Colors.green : Colors.blueGrey[700]!,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _isPlaying ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _isPlaying ? 'ACTIVE' : 'INACTIVE',
                      style: TextStyle(
                        color: _isPlaying ? Colors.green : Colors.grey,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),

                // Play/Stop Button
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _togglePlay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isPlaying ? Colors.red[700] : Colors.green[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isPlaying ? Icons.stop_circle : Icons.play_circle_filled,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _isPlaying ? 'STOP' : 'START',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Sound Selection
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _soundFiles.length,
              itemBuilder: (context, index) {
                final sound = _soundFiles[index];
                final isSelected = index == _selectedSoundIndex;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? sound['color'] : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: sound['color'].withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        sound['icon'],
                        color: sound['color'],
                        size: 28,
                      ),
                    ),
                    title: Text(
                      sound['title'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      sound['subtitle'],
                      style: TextStyle(
                        color: Colors.blueGrey[300],
                        fontSize: 13,
                      ),
                    ),
                    trailing: Radio<int>(
                      value: index,
                      groupValue: _selectedSoundIndex,
                      activeColor: sound['color'],
                      onChanged: _isPlaying ? null : (value) {
                        setState(() => _selectedSoundIndex = value!);
                      },
                    ),
                    onTap: _isPlaying ? null : () {
                      setState(() => _selectedSoundIndex = index);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
