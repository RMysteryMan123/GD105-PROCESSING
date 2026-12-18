import processing.sound.*;
SoundFile song;

// GAME
boolean gameStarted = false;
boolean gameOver = false;

int hits = 0;
int misses = 0;

float targetY = 500;
float noteSpeed = 5;

// EFFECTS
boolean showHit = false;
boolean showMiss = false;
int effectTimer = 0;

// LANES
Button[] buttons = new Button[5];
char[] letters = {'D', 'F', 'J', 'K', 'L'};
color[] laneColors = new color[5];

// CURRENT NOTE
Note currentNote;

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
    buttons[i] =
      new Button(
      new PVector(100 + i * 100, targetY),
      letters[i],
      laneColors[i]
      );
  }

  currentNote = new Note(int(random(5)));
}

void draw()
{
  background(#151313);
  // Lanes
  stroke(255);
  strokeWeight(6);

  for (int i = 0; i < 5; i++)
  {
    line(100 + i * 100, 0,
      100 + i * 100, height);
  }

  // Buttons
  for (int i = 0; i < buttons.length; i++)
  {
    buttons[i].run();
  }

  // Note
  if (!gameOver)
  {
    currentNote.run();
  }

  // Missed note
  if (currentNote.pos.y > height && !gameOver)
  {
    misses++;
    showMiss = true;
    showHit = false;
    effectTimer = 30;
    currentNote = new Note(int(random(5)));
  }

  // Hit effect
  if (showHit)
  {
    fill(0, 255, 0);
    circle(60, 60, 50);
  }

  // Miss effect
  if (showMiss)
  {
    fill(255, 0, 0);
    circle(60, 60, 50);
  }

  if (effectTimer > 0)
  {
    effectTimer--;
  } else
  {
    showHit = false;
    showMiss = false;
  }

  // Scores
  fill(255);
  textAlign(LEFT, TOP);
  text("Hits: " + hits, 20, 20);

  textAlign(RIGHT, TOP);
  text("Misses: " + misses,
    width - 20,
    20);

  // Song finished
  if (gameStarted && !song.isPlaying())
  {
    gameOver = true;
  }

  // End Screen
  if (gameOver)
  {
    fill(0, 200);
    rect(0, 0, width, height);
    fill(255);
    textAlign(CENTER, CENTER);
    if (hits >= misses)
    {
      text(
        "You did alright!\nClick to play again!",
        width / 2,
        height / 2
        );
    } else
    {
      text(
        "You suck.\nGet out of my face.",
        width / 2,
        height / 2
        );
    }
  }

  // Start Message
  if (!gameStarted)
  {
    fill(255);
    text(
      "Press SPACE to Start",
      width/2,
      height/2
      );
  }
}

void keyPressed()
{
  // START
  if (!gameStarted && key == ' ')
  {
    gameStarted = true;
    song.play();
  }
  int lanePressed = -1;
  if (key == 'd' || key == 'D') lanePressed = 0;
  if (key == 'f' || key == 'F') lanePressed = 1;
  if (key == 'j' || key == 'J') lanePressed = 2;
  if (key == 'k' || key == 'K') lanePressed = 3;
  if (key == 'l' || key == 'L') lanePressed = 4;

  if (lanePressed != -1)
  {
    if (lanePressed == currentNote.lane &&
      abs(currentNote.pos.y - targetY) < 50)
    {
      hits++;
      showHit = true;
      showMiss = false;
      effectTimer = 30;
      currentNote = new Note(int(random(5)));
    } else
    {
      misses++;
      showMiss = true;
      showHit = false;
      effectTimer = 30;
    }
  }
}

void mousePressed()
{
  if (gameOver)
  {
    hits = 0;
    misses = 0;
    gameOver = false;
    generateColors();
    for (int i = 0; i < buttons.length; i++)
    {
      buttons[i].buttonColor =
        laneColors[i];
    }

    currentNote =
      new Note(
      int(random(5))
      );
    song.stop();
    song.play();
  }
}

void generateColors()
{
  for (int i = 0; i < laneColors.length; i++)
  {
    laneColors[i] =
      color(
      random(50, 255),
      random(50, 255),
      random(50, 255)
      );
  }
}

// BUTTON CLASS
//=====================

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
    fill(buttonColor);
    circle(pos.x, pos.y, 70);
    fill(0);
    textAlign(CENTER, CENTER);
    text(letter, pos.x, pos.y);
  }
}

// NOTE CLASS
//=====================

class Note
{
  PVector pos;
  int lane;
  color noteColor;
  Note(int _lane)
  {
    lane = _lane;
    pos =
      new PVector(100 + lane * 100, -50);
    noteColor =
      laneColors[lane];
  }

  void run()
  {
    move();
    display();
  }

  void move()
  {
    if (gameStarted &&
      !gameOver)
    {
      pos.y += noteSpeed;
    }
  }

  void display()
  {
    fill(noteColor);
    circle(pos.x, pos.y, 50);
  }
}
