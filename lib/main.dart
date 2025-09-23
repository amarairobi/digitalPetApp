import 'package:flutter/material.dart';
import 'dart:async'; 

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  TextEditingController _nameController = TextEditingController();
  bool _nameSet = false;

  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int _energyLevel = 100; 

  Timer? _hungerTimer;
  Timer? _winCheckTimer;
  int _happinessDuration = 0; // tracks how long happiness has stayed high
  bool _hasWon = false;
  bool _hasLost = false; 

  @override
  void initState() {
    super.initState();

    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) {
          hungerLevel = 100;
          happinessLevel -= 20;
        }

        // check loss condition
        if (hungerLevel == 100 && happinessLevel <= 10 && !_hasLost) {
          _hasLost = true;
        }

        // drain energy slowly
        if (_energyLevel > 0) {
          _energyLevel -= 2;
        }
      });
    });

    _winCheckTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (happinessLevel > 80) {
        _happinessDuration++;
        if (_happinessDuration >= 180 && !_hasWon) { 
          setState(() {
            _hasWon = true;
          });
        }
      } else {
        _happinessDuration = 0; 
      }
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winCheckTimer?.cancel();
    super.dispose();
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      _updateHunger();

   // drain energy
      if (_energyLevel > 0) {
        _energyLevel -= 10;
      }
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      _updateHappiness();

    // gives pet energy
      if (_energyLevel < 100) {
        _energyLevel += 5;
      }
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  Color _moodColor(int happinessLevel) {
    if (happinessLevel > 70) {
      return Colors.green.shade700;
    } else if (happinessLevel >= 30) {
      return Colors.yellow.shade300;
    } else {
      return Colors.red.shade900;
    }
  }

  String _moodText(int happinessLevel) {
    if (happinessLevel > 70) {
      return "Happy! 😁";
    } else if (happinessLevel >= 30) {
      return "Neutral. 😐";
    } else {
      return "Just plain unhappy. 😠";
    }
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
      }

  
      if (hungerLevel == 100 && happinessLevel <= 10 && !_hasLost) {
        _hasLost = true;
      }
    });
  }


  Color _energyColor(int level) {
    if (level > 70) {
      return Colors.green.shade700;
    } else if (level > 40) {
      return Colors.yellow.shade300;
    } else {
      return Colors.red.shade900;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Enter Pet Name',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(height: 10.0),
            ElevatedButton(
              onPressed: () {
                if (_nameController.text.isNotEmpty) {
                  setState(() {
                    petName = _nameController.text;
                  });
                }
              },
              child: Text('Confirm Name'),
            ),
            SizedBox(height: 20.0),
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                _moodColor(happinessLevel),
                BlendMode.modulate,
              ),
              child: Image.asset(
                'assets/images/cat.png',
                width: 150,
                height: 150,
              ),
            ),
            SizedBox(height: 12.0),
            Text(
              'Name: $petName',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 12.0),
            Text(
              'Happiness Level: $happinessLevel',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 12.0),
            Text(
              'Hunger Level: $hungerLevel',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 12.0),
            Text(
              _moodText(happinessLevel),
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 12.0),
            Text(
              'Energy Level: $_energyLevel',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 6.0),
            LinearProgressIndicator(
              value: _energyLevel / 100,
              minHeight: 12,
              backgroundColor: Colors.blue[100],
              color: _energyColor(_energyLevel),
            ),
            SizedBox(height: 24.0),
            if (_hasWon)
              Text(
                "Congrats, you win! You kept your pet happy for longer than three minutes! :)",
                style: TextStyle(fontSize: 18.0, color: Colors.blue),
                textAlign: TextAlign.center,
              ),
            if (_hasLost)
              Text(
                "Game over! Your pet got too hungry and unhappy, c'mon now.",
                style: TextStyle(fontSize: 18.0, color: Colors.red),
                textAlign: TextAlign.center,
              ),
            SizedBox(height: 12.0),
            ElevatedButton(
              onPressed: _playWithPet,
              child: Text('Play with Your Pet'),
            ),
            SizedBox(height: 12.0),
            ElevatedButton(
              onPressed: _feedPet,
              child: Text('Feed Your Pet'),
            ),
          ],
        ),
      ),
    );
  }
}

