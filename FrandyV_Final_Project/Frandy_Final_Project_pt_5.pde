import processing.sound.*;
SoundFile song;

// GAME
boolean gameStarted = false;
boolean gameOver = false;
boolean songStarted = false;
int hits = 0;
int misses = 0;
int score = 0;
int previousScore = 0;
float targetY = 500;
float noteSpeed = 5;

// TIMING
int startTime;
float songTime = 0;
float noteEnd = 40;
float repeatTime = 13;

// BREAK TIMER
float breakStart = 40;
float breakEnd = 69;
boolean breakTime = false;

// NOTE TRAVEL TIME
float travelTime = 550.0 / (noteSpeed * 50.0);

// HIT WINDOW
float hitWindow = 0.16;

// EFFECTS
boolean showHit = false;
boolean showMiss = false;
int hitTimer = 0;
int missTimer = 0;

// LANES
Button[] buttons = new Button[5];
char[] letters = {'D', 'F', 'J', 'K', 'L'};
color[] laneColors = new color[5];

// ALL GAME TEXT
String[] gameText = {
  "Press SPACE to Start",
  "Hits: ",
  "Misses: ",
  "Previous Score: ",
  "Current Score: ",
  "You are amazing!",
  "You did OK.",
  "Were you even trying?",
  "That was rough.",
  "Score: ",
  "Accuracy: ",
  "Click to Play Again!",
  "You seriously need practice.",
  "BREAK",
  "Seconds Remaining"
};

// NOTE TIMES
float[] noteTimes = {
  0.0,
  0.5,
  1.0,
  2.0,
  2.5,
  3.0,
  3.5,
  4.0,
  4.3,
  4.5,
  5.0,
  5.5,
  6.0,
  7.0,
  7.5,
  8.0,
  8.3,
  8.5,
  9.0,
  9.5,
  10.0,
  10.5,
  11.0,
  11.5,
  12.0,
  12.5
};

// NOTE LANES
int[][] noteLanes = {
  {1},
  {2, 4},
  {3, 4},
  {2, 4},
  {2},
  {3},
  {2},
  {2},
  {3},
  {4},
  {2},
  {3},
  {4, 5},
  {2},
  {3},
  {4},
  {2},
  {2},
  {3},
  {4},
  {3},
  {4},
  {3},
  {4},
  {2},
  {1, 3}
};

// FALLING NOTES
ArrayList<Note> notes = new ArrayList<Note>();

void setup()
{
  size(600, 600);
  song = new SoundFile(this, "takewhatyouwant.mp3");
  textAlign(CENTER, CENTER);
  textSize(24);
  setupGame();
}

void setupGame()
{
  generateColors();
  for (int i = 0; i < buttons.length; i++)
  {
    buttons[i] = new Button(
      new PVector(100 + i * 100, targetY),
      letters[i],
      laneColors[i]
      );
  }
  createNotes();
}

// CREATE TIMED NOTES
void createNotes()
{
  notes.clear();

  // Repeat notes until 40 seconds
  for (float repeat = 0; repeat < noteEnd; repeat += repeatTime)
  {
    for (int i = 0; i < noteTimes.length; i++)
    {
      float time = noteTimes[i] + repeat;
      if (time < noteEnd)
      {
        for (int j = 0; j < noteLanes[i].length; j++)
        {
          int lane = noteLanes[i][j] - 1;
          notes.add(new Note(lane, time));
        }
      }
    }
  }
}


void draw()
{
  background(#151313);

  // START SCREEN
  if (!gameStarted)
  {
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(24);
    text(gameText[0], width/2, height/2);
    return;
  }

  // UPDATE SONG TIME
  if (!gameOver)
  {
    songTime = (millis() - startTime) / 1000.0 - travelTime;
    // ORIGINAL MUSIC TIMING
    if (!songStarted && songTime >= 0)
    {
      song.play();
      songStarted = true;
    }
  }

  // CHECK BREAK TIME
  breakTime = songTime >= breakStart &&
    songTime < breakEnd &&
    !gameOver;

  // LANES
  stroke(255);
  strokeWeight(6);

  for (int i = 0; i < 5; i++)
  {
    line(100 + i * 100, 0, 100 + i * 100, height);
  }

  // BUTTONS
  for (int i = 0; i < buttons.length; i++)
  {
    buttons[i].run();
  }

  // FALLING NOTES
  if (!gameOver && !breakTime)
  {
    for (Note n : notes)
    {
      n.run();

      // AUTOMATIC MISS
      if (!n.finished && songTime > n.hitTime + hitWindow)
      {
        n.finished = true;
        misses++;
        showMiss = true;
        missTimer = 30;
      }
    }
  }

  // HIT CIRCLE - LEFT
  noStroke();

  if (showHit)
  {
    fill(0, 255, 0);
  } else
  {
    fill(0, 80, 0);
  }

  circle(60, 85, 50);

  // MISS CIRCLE - RIGHT
  if (showMiss)
  {
    fill(255, 0, 0);
  } else
  {
    fill(80, 0, 0);
  }

  circle(width - 60, 85, 50);

  // EFFECT TIMERS
  if (hitTimer > 0)
  {
    hitTimer--;
  } else
  {
    showHit = false;
  }

  if (missTimer > 0)
  {
    missTimer--;
  } else
  {
    showMiss = false;
  }

  // SCOREBOARD
  fill(255);
  textSize(18);

  // HITS
  textAlign(LEFT, TOP);
  text(gameText[1] + hits, 20, 20);

  // MISSES
  textAlign(RIGHT, TOP);
  text(gameText[2] + misses, width - 20, 20);

  // PREVIOUS SCORE
  textAlign(CENTER, TOP);
  text(gameText[3] + previousScore, width/2, 20);

  // CURRENT SCORE
  text(gameText[4] + score, width/2, 50);

  // SONG FINISHED
  // Do not end the game before the break finishes
  if (!gameOver &&
    songStarted &&
    songTime >= breakEnd &&
    !song.isPlaying())
  {
    gameOver = true;
  }

  // BREAK SCREEN
  if (breakTime)
  {
    displayBreak();
  }

  // END SCREEN
  if (gameOver)
  {
    displayEndScreen();
  }
}

// BREAK TIMER
void displayBreak()
{
  int secondsLeft = max(0, ceil(breakEnd - songTime));

  // DARK BACKGROUND
  noStroke();
  fill(0, 220);
  rect(0, 150, width, 300);

  // BREAK TEXT
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(45);
  text(gameText[13], width/2, 215);

  // COUNTDOWN TIMER
  fill(0, 255, 100);
  textSize(90);
  text(secondsLeft, width/2, 310);

  // SECONDS REMAINING
  fill(255);
  textSize(20);
  text(gameText[14], width/2, 395);
}

// END SCREEN
void displayEndScreen()
{
  fill(0, 200);
  noStroke();
  rect(0, 0, width, height);
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(24);

  float percentage = 0;

  if (hits + misses > 0)
  {
    percentage = ((float)hits / (hits + misses)) * 100;
  }

  String message = "";
  if (percentage >= 100)
  {
    message = gameText[5];
  } else if (percentage >= 55)
  {
    message = gameText[6];
  } else if (percentage >= 35)
  {
    message = gameText[7];
  } else
  {
    message = gameText[8];
  }

  message += "\n\n" +
    gameText[9] + score +
    "\n" +
    gameText[10] + int(percentage) + "%";

  if (percentage < 35)
  {
    message += "\n\n" + gameText[12];
  }
  message += "\n\n" + gameText[11];
  text(message, width/2, height/2);
}

// KEYBOARD
void keyPressed()
{
  // START GAME
  if (!gameStarted && key == ' ')
  {
    startGame();
    return;
  }

  // DISABLE KEYS DURING BREAK
  if (!gameStarted || gameOver || breakTime)
  {
    return;
  }

  int lanePressed = -1;
  if (key == 'd' || key == 'D') lanePressed = 0;
  if (key == 'f' || key == 'F') lanePressed = 1;
  if (key == 'j' || key == 'J') lanePressed = 2;
  if (key == 'k' || key == 'K') lanePressed = 3;
  if (key == 'l' || key == 'L') lanePressed = 4;

  if (lanePressed != -1)
  {
    boolean hitNote = false;
    Note closestNote = null;
    float closestDistance = hitWindow;

    // FIND CLOSEST NOTE
    for (Note n : notes)
    {
      if (!n.finished && n.lane == lanePressed)
      {
        float distance = abs(songTime - n.hitTime);
        if (distance <= closestDistance)
        {
          closestDistance = distance;
          closestNote = n;
        }
      }
    }

    if (closestNote != null)
    {
      closestNote.finished = true;
      hitNote = true;
    }
    if (hitNote)
    {
      hits++;
      score += 150;
      showHit = true;
      hitTimer = 30;
    } else
    {
      misses++;
      showMiss = true;
      missTimer = 30;
    }
  }
}


// START GAME
void startGame()
{
  song.stop();
  gameStarted = true;
  gameOver = false;
  songStarted = false;
  breakTime = false;
  hits = 0;
  misses = 0;
  score = 0;
  songTime = -travelTime;
  startTime = millis();
  showHit = false;
  showMiss = false;
  hitTimer = 0;
  missTimer = 0;
  createNotes();
}

// REPLAY GAME
void mousePressed()
{
  if (gameOver)
  {
    previousScore = score;
    generateColors();
    for (int i = 0; i < buttons.length; i++)
    {
      buttons[i].buttonColor = laneColors[i];
    }
    startGame();
  }
}

// RANDOM BRIGHT COLORS
void generateColors()
{
  colorMode(HSB, 360, 100, 100);
  for (int i = 0; i < laneColors.length; i++)
  {
    laneColors[i] = color(
      random(360),
      random(75, 100),
      random(85, 100));
  }
  colorMode(RGB, 255);
}

// BUTTON CLASS
class Button
{
  PVector pos;
  char letter;
  color buttonColor;
  Button(PVector _pos, char _letter, color _buttonColor)
  {
    pos = _pos;
    letter = _letter;
    buttonColor = _buttonColor;
  }

  void run()
  {
    display();
  }

  void display()
  {
    stroke(255);
    strokeWeight(2);
    fill(buttonColor);
    circle(pos.x, pos.y, 70);
    fill(0);
    textAlign(CENTER, CENTER);
    textSize(24);
    text(letter, pos.x, pos.y);
  }
}

// NOTE CLASS
class Note
{
  PVector pos;
  int lane;
  color noteColor;
  float hitTime;
  boolean finished = false;
  Note(int _lane, float _hitTime)
  {
    lane = _lane;
    hitTime = _hitTime;
    pos = new PVector(100 + lane * 100, -50);
    noteColor = laneColors[lane];
  }

  void run()
  {
    if (!finished)
    {
      move();
      if (pos.y >= -50 && pos.y <= height)
      {
        display();
      }
    }
  }

  void move()
  {
    float speed = noteSpeed * 60;
    pos.y = targetY +
      (songTime - hitTime) * speed;
  }

  void display()
  {
    stroke(255);
    strokeWeight(2);
    fill(noteColor);
    circle(pos.x, pos.y, 50);
  }
}
