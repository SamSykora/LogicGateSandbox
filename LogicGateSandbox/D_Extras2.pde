
interface Component {
}





//================================================== 7-Segment Display ==================================================

class SevenSeg extends LogicGate implements Component {
  final static int barWidth = 15, barLength = 45, barSpacing = 7;
  final color onColor = color(255, 0, 0), offColor = color(45);
  final String[] labels = {"A", "B", "C", "D", "E", "F", "G"};


  SevenSeg(int x, int y) {
    super("7-SEG", 7, 7, x, y);
    disableOutput();

    for (int i = 0; i < 7; i++) addInput();
    boxWidth += 65;
    boxHeight += 65;
  }



  void calculateOutput() {
  }

  void changeType() {
  }


  private void disableOutput() {
    outputs.clear();
    outputDot = null;
  }

  @Override
    void addInput() {
    super.addInput();

    //LABEL EACH INPUT BY COUNT
    inputs.get( inputs.size()-1 ).dotText = labels[inputs.size()-1];
  }



  @Override
    void draw() {
    drawPreliminary();


    //---------- DRAW BODY ----------
    rectMode(CENTER);

    //DRAW GREY BACKGROUND
    fill(120);
    rect(x, y, boxWidth, boxHeight);
    noStroke();


    //---------- DRAW SEGMENTS ----------
    //DRAW TOP SEGMENT
    if (inputs.get(0).inputValue) {  //DRAW ON
      fill(onColor);
      rect(x, y - barLength - barSpacing/2, barLength, barWidth);
    } else {  //DRAW OFF
      fill(offColor);
      rect(x, y - barLength - barSpacing/2, barLength, barWidth);
    }

    //DRAW TOP RIGHT SEGMENT
    if (inputs.get(1).inputValue) {  //DRAW ON
      fill(onColor);
      rect(x + barLength/2 + barSpacing, y - barLength/2 - barSpacing/2, barWidth, barLength);
    } else {  //DRAW OFF
      fill(offColor);
      rect(x + barLength/2 + barSpacing, y - barLength/2 - barSpacing/2, barWidth, barLength);
    }

    //DRAW BOTTOM RIGHT SEGMENT
    if (inputs.get(2).inputValue) {  //DRAW ON
      fill(onColor);
      rect(x + barLength/2 + barSpacing, y + barLength/2 + barSpacing/2, barWidth, barLength);
    } else {  //DRAW OFF
      fill(offColor);
      rect(x + barLength/2 + barSpacing, y + barLength/2 + barSpacing/2, barWidth, barLength);
    }
    //DRAW BOTTOM SEGMENT
    if (inputs.get(3).inputValue) {  //DRAW ON
      fill(onColor);
      rect(x, y + barLength + barSpacing/2, barLength, barWidth);
    } else {  //DRAW OFF
      fill(offColor);
      rect(x, y + barLength + barSpacing/2, barLength, barWidth);
    }

    //DRAW BOTTOM LEFT SEGMENT
    if (inputs.get(4).inputValue) {  //DRAW ON
      fill(onColor);
      rect(x - barLength/2 - barSpacing, y + barLength/2 + barSpacing/2, barWidth, barLength);
    } else {  //DRAW OFF
      fill(offColor);
      rect(x - barLength/2 - barSpacing, y + barLength/2 + barSpacing/2, barWidth, barLength);
    }

    //DRAW TOP LEFT SEGMENT
    if (inputs.get(5).inputValue) {  //DRAW ON
      fill(onColor);
      rect(x - barLength/2 - barSpacing, y - barLength/2 - barSpacing/2, barWidth, barLength);
    } else {  //DRAW OFF
      fill(offColor);
      rect(x - barLength/2 - barSpacing, y - barLength/2 - barSpacing/2, barWidth, barLength);
    }

    //DRAW MIDDLE SEGMENT
    if (inputs.get(6).inputValue) {  //DRAW ON
      fill(onColor);
      rect(x, y, barLength, barWidth);
    } else {  //DRAW OFF
      fill(offColor);
      rect(x, y, barLength, barWidth);
    }


    super.draw();
  }

  @Override
    void updateMenuStats() {
    super.updateMenuStats();

    modeCountStat = "1 / 1";
  }
}


//================================================== BCD To 7-Segment Decoder ==================================================

class BCDSevSegDecoder extends LogicGate implements Component {
  final static int barWidth = 10, barLength = 45, barSpacing = 7;
  final color onColor = color(255, 0, 0), offColor = color(50);
  final String[] labels = {"4", "2", "1", "A", "B", "C", "D", "E", "F", "G"};


  BCDSevSegDecoder(int x, int y) {
    super("BCD TO 7-SEG\nDECODER", 6, 6, x, y);

    for (int i = 0; i < 6; i++) addInput();
    while (outputs.size() < 10) addOutput();

    //SET FIRST OUTPUT DOT LABEL
    outputDot.dotText = "4";

    boxWidth += 45;
    boxHeight += 45;
  }



  void calculateOutput() {
    //IF THE INPUTS AND OUTPUTS HAVE NOT ALL BEEN MADE, DO NOTHING
    if (inputs.size() < 6 || outputs.size() < 10) return;

    boolean[] outVal = {false, false, false, false, false, false, false};


    //---------- GET THE WHOLE NUMBER ----------
    //ADD UP THE INPUTS
    int number = 0;
    if (inputs.get(0).inputValue) number += 32;
    if (inputs.get(1).inputValue) number += 16;
    if (inputs.get(2).inputValue) number += 8;
    if (inputs.get(3).inputValue) number += 4;
    if (inputs.get(4).inputValue) number += 2;
    if (inputs.get(5).inputValue) number += 1;


    //---------- SPLIT INTO TENS AND ONES ----------
    int tens = number / 10;  //0 to 6, goes to the next digit
    int ones = number % 10;  //0 to 9, goes to the 7-seg


    //---------- 0-9 ----------
    //#0
    if (ones == 0) {
      outVal = new boolean[] {true, true, true, true, true, true, false};      //a, b, c, d, e, f ... not: g

      //#1
    } else if (ones == 1) {
      outVal = new boolean[] {false, true, true, false, false, false, false};  //b, c ... not: a, d, e, f, g

      //#2
    } else if (ones == 2) {
      outVal = new boolean[] {true, true, false, true, true, false, true};     //a, b, d, e, g ... not: c, f

      //#3
    } else if (ones == 3) {
      outVal = new boolean[] {true, true, true, true, false, false, true};     //a, b, c, d, g ... not: e, f

      //#4
    } else if (ones == 4) {
      outVal = new boolean[] {false, true, true, false, false, true, true};    //b, c, f, g ... not: a, d, e

      //#5
    } else if (ones == 5) {
      outVal = new boolean[] {true, false, true, true, false, true, true};     //a, c, d, f, g ... not: b, e

      //#6
    } else if (ones == 6) {
      outVal = new boolean[] {true, false, true, true, true, true, true};      //a, c, d, e, f, g ... not: b

      //#7
    } else if (ones == 7) {
      outVal = new boolean[] {true, true, true, false, false, false, false};   //a, b, c ... not: d, e, f, g

      //#8
    } else if (ones == 8) {
      outVal = new boolean[] {true, true, true, true, true, true, true};       //a, b, c, d, e, f, g ... not: none

      //#9
    } else if (ones == 9) {
      outVal = new boolean[] {true, true, true, true, false, true, true};      //a, b, c, d, f, g ... not: e
    }


    //---------- SET VALUES INTO OUTPUT DOTS ----------
    //THE FIRST 3 ARE THE TENS FOR THE NEXT DIGIT (ORDER: 4, 2, 1)
    outputs.get(0).inputValue = (tens >= 4);
    outputs.get(1).inputValue = (tens == 2 || tens == 3 || tens == 6);
    outputs.get(2).inputValue = (tens == 1 || tens == 3 || tens == 5);

    //THE REST ARE THE 7-SEG SEGMENTS, A TO G
    for (int i = 0; i < 7; i++) outputs.get(i + 3).inputValue = outVal[i];
  }

  void changeType() {
  }

  @Override
    boolean getOutputValueAt(int outputIndex) {
    if (outputIndex < 0 || outputIndex >= outputs.size()) return false;
    return outputs.get(outputIndex).inputValue;
  }


  @Override
    void addInput() {
    super.addInput();

    final int size = inputs.size();
    if (size == 1) inputs.get( size-1 ).dotText = "32";
    else if (size == 2) inputs.get( size-1 ).dotText = "16";
    else if (size == 3) inputs.get( size-1 ).dotText = "8";
    else if (size == 4) inputs.get( size-1 ).dotText = "4";
    else if (size == 5) inputs.get( size-1 ).dotText = "2";
    else if (size == 6) inputs.get( size-1 ).dotText = "1";

    //LABEL EACH INPUT BY COUNT
    //inputs.get( inputs.size()-1 ).dotText = str(inputs.size());
  }

  @Override
    void addOutput() {
    super.addOutput();

    //LABEL EACH INPUT BY COUNT
    final int index = outputs.size()-1;
    outputs.get(index).dotText = labels[index];
  }

  @Override
    void draw() {
    drawPreliminary();


    //---------- DRAW BODY ----------
    rectMode(CENTER);

    //DRAW GREY BACKGROUND
    fill(120);
    rect(x, y, boxWidth, boxHeight);


    super.draw();
  }

  @Override
    void updateMenuStats() {
    super.updateMenuStats();

    modeCountStat = "1 / 1";
  }
}










//================================================== [De]Multiplexer ==================================================
//================================================== [De]Multiplexer ==================================================

class Multiplexer extends LogicGate implements Component {
  private final float defaultBoxWidth = boxWidth, defaultboxHeight = boxHeight;
  private int inputCountLabel = 2;
  private int selectorCountLabel = 1;

  Multiplexer(int x, int y) {
    super("MUX", 11, 3, x, y);
    addInput();
    initializeMux();
  }


  void calculateOutput() {
    //GET THE NUMBER THE SELECTOR INPUTS MAKE (0 TO 7)
    int selected = 0, bitValue = 1;  //The selectors are worth 1, then 2, then 4
    for (int i = 0; i < selectorCountLabel && i < inputs.size(); i++) {
      if (inputs.get(i).inputValue) selected += bitValue;
      bitValue *= 2;
    }

    //MUX: THE NUMBER PICKS WHICH DATA INPUT IS READ. DEMUX: THE NUMBER PICKS WHICH OUTPUT IT'S SENT TO
    int inputIndex = selectorCountLabel;  //The data inputs start right after the selectors
    int outputIndex = 0;
    if (changeType) outputIndex = selected;
    else inputIndex += selected;

    //IF THE DOTS AREN'T MADE YET, DO NOTHING
    if (inputIndex >= inputs.size() || outputIndex >= outputs.size()) return;

    //SEND THE DATA INPUT TO THE SELECTED OUTPUT, AND TURN ALL THE OTHER OUTPUTS OFF
    for (int i = 0; i < outputs.size(); i++) {
      if (i == outputIndex) outputs.get(i).inputValue = inputs.get(inputIndex).inputValue;
      else outputs.get(i).inputValue = false;
    }

    //MARK THE SELECTED DATA INPUT (MUX) OR OUTPUT (DEMUX) WITH A ">", AND CLEAR IT FROM THE REST
    for (int i = selectorCountLabel; i < inputs.size(); i++) {
      if (!changeType && i == inputIndex) inputs.get(i).dotText = "I>";
      else inputs.get(i).dotText = "I";
    }
    for (int i = 0; i < outputs.size(); i++) {
      if (changeType && i == outputIndex) outputs.get(i).dotText = "O>";
      else outputs.get(i).dotText = "O";
    }
  }



  void changeType() {
    changeType = !changeType;

    //RESET ALL INPUTS
    removeAllInputConnections(this);
    inputs.clear();
    if (!changeType) addInput();  //Only the MUX starts with this input, the DEMUX makes its own

    //RESET ALL OUTPUTS
    removeAllOutputConnections(this);
    outputs.clear();
    outputs.add(outputDot);

    if (changeType) {  //Change to de-multiplexer
      initializeDemux();
    } else {  //Change to normal multiplexer
      initializeMux();
    }

    updateName();

    calculateOutput();
  }

  private void initializeMux() {
    inputCountLabel = 2;
    selectorCountLabel = 1;
    boxWidth = defaultBoxWidth;
    boxHeight = defaultboxHeight;
    minInputCount = 3;  //S1 and 2 data inputs
    outputDot.dotText = "O";

    addInput();
    addInput();
    inputs.get(0).dotText = "S1";
    //inputs.get(0).drawOnSide = true;
    moveBy(0, 0);  //Updates where the dots go, since the size could have changed
  }

  private void initializeDemux() {
    inputCountLabel = 2;
    selectorCountLabel = 1;
    boxWidth = defaultBoxWidth;
    boxHeight = defaultboxHeight;
    minInputCount = 2;  //S1 and the data input

    //S1 AND THE DATA INPUT (super, SINCE IN DEMUX MODE addInput() ADDS OUTPUTS)
    super.addInput();
    super.addInput();
    inputs.get(0).dotText = "S1";
    inputs.get(1).dotText = "I";

    //DEMUX STARTS WITH 2 OUTPUTS
    super.addOutput();
    for (IOButton outDot : outputs) outDot.dotText = "O";
    moveBy(0, 0);  //Updates where the dots go, since the size could have changed
  }

  @Override
    boolean getOutputValueAt(int outputIndex) {
    if (outputIndex < 0 || outputIndex >= outputs.size()) return false;
    return outputs.get(outputIndex).inputValue;
  }

  private void updateName() {
    if (!changeType) gateType = "MUX-" + inputCountLabel;
    else gateType = "DEMUX-" + inputCountLabel;
  }


  @Override
    void addInput() {
    //DEMUX CAN'T GO PAST 8 OUTPUTS
    if (changeType && outputs.size() >= 8) return;

    if (!changeType) super.addInput();
    else super.addOutput();

    //---------- MUX ----------
    if (!changeType) {
      if (inputs.size() == 4) {  //2 to 4
        removeAllInputConnections(this);
        for (int i = 0; i < 2; i++) super.addInput();
        inputs.get(1).dotText = "S2";
        //inputs.get(1).drawOnSide = true;
        boxWidth = boxHeight += 25;
        inputCountLabel = 4;
        selectorCountLabel = 2;
      } else if (inputs.size() == 7) {  //4 to 8
        removeAllInputConnections(this);
        for (int i = 0; i < 4; i++) super.addInput();
        inputs.get(2).dotText = "S4";
        //inputs.get(2).drawOnSide = true;
        boxWidth = boxHeight += 100;
        inputCountLabel = 8;
        selectorCountLabel = 3;
      }
    }

    //---------- DEMUX ----------
    if (changeType) {
      if (outputs.size() == 3) {  //2 to 4
        removeAllInputConnections(this);
        super.addOutput();  //The 4th output (the 3rd was just added above)
        super.addInput();   //The new selector, which pushes the data input over by one
        inputs.get(1).dotText = "S2";
        inputs.get(2).dotText = "I";
        boxWidth = boxHeight += 25;
        inputCountLabel = 4;
        selectorCountLabel = 2;
        moveBy(0, 0);
      } else if (outputs.size() == 5) {  //4 to 8
        removeAllInputConnections(this);
        for (int i = 0; i < 3; i++) super.addOutput();  //The 6th, 7th and 8th output
        super.addInput();
        inputs.get(2).dotText = "S4";
        inputs.get(3).dotText = "I";
        boxWidth = boxHeight += 100;
        inputCountLabel = 8;
        selectorCountLabel = 3;
        moveBy(0, 0);
      }
    }

    updateName();
  }

  @Override
    void removeInput() {
    //MUX REMOVES AN INPUT, BUT DEMUX REMOVES AN OUTPUT
    if (!changeType) super.removeInput();
    else {
      if (outputs.size() <= 2) return;  //Demux always keeps at least 2 outputs
      super.removeOutput();
    }


    //---------- MUX ----------
    if (!changeType) {
      if (inputs.size() == 10) {  //8 to 4
        removeAllInputConnections(this);
        for (int i = 0; i < 4; i++) super.removeInput();
        inputs.get(2).dotText = "I";
        //inputs.get(2).drawOnSide = false;
        boxWidth = boxHeight -= 100;
        inputCountLabel = 4;
        selectorCountLabel = 2;
      } else if (inputs.size() == 5) {  //4 to 2
        removeAllInputConnections(this);
        for (int i = 0; i < 2; i++) super.removeInput();
        inputs.get(1).dotText = "I";
        //inputs.get(1).drawOnSide = false;
        boxWidth = boxHeight -= 25;
        inputCountLabel = 2;
        selectorCountLabel = 1;
      }
    }

    //---------- DEMUX ----------
    if (changeType) {
      if (outputs.size() == 7) {  //8 to 4
        removeAllInputConnections(this);
        for (int i = 0; i < 3; i++) super.removeOutput();
        super.removeInput();  //The data input, then the old S4 becomes the data input
        inputs.get(2).dotText = "I";
        boxWidth = boxHeight -= 100;
        inputCountLabel = 4;
        selectorCountLabel = 2;
        moveBy(0, 0);
      } else if (outputs.size() == 3) {  //4 to 2
        removeAllInputConnections(this);
        super.removeOutput();
        super.removeInput();  //The data input, then the old S2 becomes the data input
        inputs.get(1).dotText = "I";
        boxWidth = boxHeight -= 25;
        inputCountLabel = 2;
        selectorCountLabel = 1;
        moveBy(0, 0);
      }
    }

    updateName();
  }


  //DEMUX ADDS/REMOVES OUTPUTS, SO SHOW THE OUTPUT COUNT IN THE MENU INSTEAD OF THE INPUT COUNT
  @Override
    void updateMenuStats() {
    super.updateMenuStats();

    if (changeType) {
      inputCurMaxStat = outputs.size() + " / 8";
      inputMinStat = "2";
    }
  }

  @Override
    void draw() {
    drawPreliminary();


    //---------- DRAW BODY ----------
    rectMode(CENTER);

    //DRAW GREY BACKGROUND
    fill(120);
    rect(x, y, boxWidth, boxHeight);


    super.draw();
  }
}





//================================================== Constant ==================================================

class Constant extends LogicGate {
  Constant(int x, int y) {
    super("CONSTANT\nOFF", 0, 0, x, y);
  }

  void calculateOutput() {
    //---------- GATE LOGIC ----------
    outputResult = changeType;
  }

  @Override
    void updateInput(int whichInput, boolean inputValue) {
    inputs.get(0).inputValue = inputValue;
  }

  void changeType() {
    changeType = !changeType;

    if (!changeType) gateType = "CONSTANT\nOFF";
    else gateType = "CONSTANT\nON";

    calculateOutput();
  }




  @Override
    void draw() {
    drawPreliminary();


    //---------- DRAW BODY ----------
    rectMode(CENTER);

    //DRAW GREY BORDER
    fill(150);
    rect(x, y, boxWidth, boxHeight);

    //DRAW DISPLAY COLOR
    noStroke();
    if (!changeType) fill(255, 0, 0);
    else fill(0, 255, 0);
    rect(x, y, boxWidth - boxWidth/4, boxHeight - boxWidth/4);


    super.draw();
  }
}
