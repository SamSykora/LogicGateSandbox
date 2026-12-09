//CURRENT VERSION v1.3
//Hours Worked On: 5.5 hours, 3.5 hours, 3 hours, 8 hours, 4.5 hours, 5.5 hours, 10 hours, 4 hours, 4.5 hours, 1.5 hours, 6 hours, 2 hours
//TOTAL: 58 hours




//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ MAIN ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


PFont font;

void setup() {
  size(1260, 840, P2D);
  windowResizable(true);
  pixelDensity(1);  //pixelDensity(displayDensity());
  windowMove( (displayWidth - width)/2, (displayHeight - height)/2);
  windowTitle("Logic Gate Sandbox");
  frameRate(60);
  smooth(3);  //smooth(8);

  font = createFont("SansSerif", 50, true);
  textFont(font);
  menuHeight = height-85;

  initializeGateMenu();
  initializeTopMenu();
  maxCameraTravelDistance = width*2;

  dev();
  optimizer();

  println("========================= Sketch Started... =========================\n");
}

void optimizer() {
  hint(DISABLE_DEPTH_TEST);
  hint(DISABLE_DEPTH_MASK);
  hint(DISABLE_DEPTH_SORT);
  hint(DISABLE_STROKE_PERSPECTIVE);

  hint(DISABLE_OPENGL_ERRORS);
  hint(DISABLE_TEXTURE_MIPMAPS);
}


void dev() {
  //SevenSeg ss = new SevenSeg(width/2, height/2);
  //allLogicGates.add(ss);

  //BCDSevSegDecoder ssd = new BCDSevSegDecoder(width/2, height/2 - 100);
  //allLogicGates.add(ssd);
  
  //Multiplexer mp = new Multiplexer(width/2, height/2);
  //allLogicGates.add(mp);
  
  //Constant c = new Constant(width/2, height/2);
  //allLogicGates.add(c);
}



void draw() {
  background(0);

  runSaveAndLoad();
  mainTickLoop();

  //---------- DRAW EVERYTHING CAMERA ----------
  cameraSequencer();

  //---------- DRAW EVERYTHING LOGIC ----------
  //MOVE EVERYTHING INTO PLACE
  for (LogicGate logicGate : allLogicGates) logicGate.updatePosistions();

  //DRAW ALL CONNECTIONS
  for (LogicGate logicGate : allLogicGates) for (Connection con : logicGate.getOutputConnections()) con.draw();

  //DRAW ALL LOGIC GATE BODIES
  textAlign(CENTER, CENTER);
  for (LogicGate logicGate : allLogicGates) logicGate.draw();

  //DRAW ALL IO DOTS
  //for (LogicGate logicGate : allLogicGates) logicGate.drawDots();

  //DRAW ALL TEXT
  //textAlign(CENTER, CENTER);
  //for (LogicGate logicGate : allLogicGates) logicGate.drawLabels();

  //---------- DRAW UI ----------
  checkWindowResize();
  moveGroup();  //GROUP SELECETION (WHITE BORDER)
  uiSequencer();
  drawSelectionBox();  //GROUP SELECETION (WHITE BORDER)
}







//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Main Game Loop ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

boolean pauseTickLoop = false, doNextTick = false, doNextHalfTick = false;
int tickDelayMs = 50, lastTickTime = 0;


//================================================== Tick Sequencer ==================================================


boolean doneTickFirstHalf = false;

void mainTickLoop() {
  //IF PAUSED, ONLY STEP WHEN TOLD
  if (pauseTickLoop) {
    //FULL STEP
    if (doNextTick) {
      tick();
      doneTickFirstHalf = false;  //A full tick finishes the cycle, so the next half tick starts fresh
      doNextTick = false;
    }

    //HALF STEP
    if (doNextHalfTick) {
      halfTick();
      doNextHalfTick = false;
    }

    //THEN DO NOT DO AUTOMATIC LOOP
    return;
  }

  if (millis() - lastTickTime >= tickDelayMs) {
    tick();
    lastTickTime = millis();
  }
}


void tick() {
  cleanUpBoard();

  //PHASE 1: EVERY GATE FIGURES OUT ITS OUTPUT
  tickUpdateOutputs();
  //PHASE 2: EVERY WIRE CARRIES OUTPUTS TO INPUTS
  tickUpdateInputs();
}


void halfTick() {
  cleanUpBoard();

  //FIRST HALF IS PHASE 1, SECOND HALF IS PHASE 2
  if (!doneTickFirstHalf) {
    tickUpdateOutputs();
    doneTickFirstHalf = true;
  } else {
    tickUpdateInputs();
    doneTickFirstHalf = false;
  }
}






void cleanUpBoard() {
  //---------- REMOVE THINGS ----------
  for (LogicGate logicGate : allLogicGates) {
    //REMOVE CONNECTION IF THERE'S NO CONNECTIONS TO ANY INPUTS
    for (Connection con : logicGate.getOutputConnections()) {
      if (!con.settingOutput && con.allConnectedToInputs.size() <= 0) con.removeAllConnections();
    }

    //RESET INPUTS TO FALSE IF THERE IS NO CONNECTION TO THEM
    for (LogicGate.IOButton inputDot : logicGate.inputs) if (!inputDot.hasConnectionFromOutput) inputDot.inputValue = false;
  }
}

void tickUpdateOutputs() {
  for (LogicGate logicGate : allLogicGates) logicGate.calculateOutput();
}

void tickUpdateInputs() {
  for (LogicGate logicGate : allLogicGates) for (Connection con : logicGate.getOutputConnections()) con.transferValue();
}













////================================================== Frame Timing ==================================================
//long[] sectionTime = new long[6];
//long lastMark = 0;
//String[] sectionNames = {"pre", "wires", "bodies", "dots", "text", "ui"};


////ADDS THE TIME SINCE THE LAST MARK TO THE GIVEN SECTION
//void markTime(int section) {
//  long now = System.nanoTime();
//  sectionTime[section] += now - lastMark;
//  lastMark = now;
//}


//void showTimings() {
//  //ONLY EVERY 30 FRAMES
//  if (frameCount % 30 != 0) return;

//  //MAKE THE TEXT: THE AVERAGE MILLISECONDS PER FRAME OF EACH SECTION
//  String result = int(frameRate) + " fps | ";
//  float total = 0;
//  for (int i = 0; i < sectionTime.length; i++) {
//    float ms = sectionTime[i] / 30.0 / 1000000.0;
//    total += ms;
//    result += sectionNames[i] + " " + nf(ms, 0, 1) + "   ";
//    sectionTime[i] = 0;
//  }
//  result += "| draw() " + nf(total, 0, 1) + " ms of " + nf(1000.0 / frameRate, 0, 1) + " ms per frame";

//  println(result);
//}



//void draw() {
//  background(0);

//  runSaveAndLoad();
//  mainTickLoop();

//  //---------- DRAW EVERYTHING CAMERA ----------
//  cameraSequencer();

//  //---------- DRAW EVERYTHING LOGIC ----------
//  //MOVE EVERYTHING INTO PLACE
//  for (LogicGate logicGate : allLogicGates) logicGate.updatePosistions();

//  lastMark = System.nanoTime();


//  //DRAW ALL CONNECTIONS
//  for (LogicGate logicGate : allLogicGates) for (Connection con : logicGate.getOutputConnections()) con.draw();
//  markTime(0);

//  //DRAW ALL LOGIC GATE BODIES
//  for (LogicGate logicGate : allLogicGates) logicGate.draw();
//  markTime(1);

//  //DRAW ALL IO DOTS
//  for (LogicGate logicGate : allLogicGates) logicGate.drawDots();
//  markTime(2);

//  //DRAW ALL TEXT
//  textAlign(CENTER, CENTER);
//  for (LogicGate logicGate : allLogicGates) logicGate.drawLabels();
//  markTime(3);

//  //---------- DRAW UI ----------
//  checkWindowResize();
//  moveGroup();  //GROUP SELECETION (WHITE BORDER)
//  uiSequencer();
//  drawSelectionBox();  //GROUP SELECETION (WHITE BORDER)

//  markTime(4);
//  showTimings();
//}
