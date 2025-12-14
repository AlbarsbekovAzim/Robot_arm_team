#include <IRremote.hpp>
#include <Servo.h>

int RECV_PIN = 2;
int LED_PIN = 4;

int SERVO1_PIN = 3;
int SERVO2_PIN = 5;
int SERVO3_PIN = 6;
int SERVO4_PIN = 9;

Servo myServo1;
Servo myServo2;
Servo myServo3;
Servo myServo4;

bool isActive = true;

int step = 7;

int pos1 = 90;
int pos2 = 90;
int pos3 = 90;
int pos4 = 90;

int save1pos1 = 90;
int save1pos2 = 90;
int save1pos3 = 90;
int save1pos4 = 90;

int save2pos1 = 90;
int save2pos2 = 90;
int save2pos3 = 90;
int save2pos4 = 90;

bool isRunning = false;
unsigned long lastStepTime;
int stepIndex = 0;
int currentSequence = 0;
int seqChoise = 1;
int maxChoises = 3;

void setup() {

  pinMode(LED_PIN, OUTPUT);
  
  myServo1.attach(SERVO1_PIN);
  myServo1.write(pos1);  // стартовая позиция
  
  myServo2.attach(SERVO2_PIN);
  myServo2.write(pos2);  // стартовая позиция
  
  myServo3.attach(SERVO3_PIN);
  myServo3.write(pos3);  // стартовая позиция
  
  myServo4.attach(SERVO4_PIN);
  myServo4.write(pos4);  // стартовая позиция

  IrReceiver.begin(RECV_PIN, ENABLE_LED_FEEDBACK);
  
}

void loop() {
  
  if (IrReceiver.decode()) {

    uint8_t command = IrReceiver.decodedIRData.command;

    if (command == 0x9) {   // кнопка "EQ(turn ON/OFF)"
      isActive = !isActive;
      delay(500);
    }

    if (isActive) {

      digitalWrite(LED_PIN, HIGH);

      if (command == 0x43) {   // кнопка "pause"
        isRunning = false;
        stepIndex = 0;
      }

      if (!isRunning) {

        if (command == 0x0C) {   // кнопка "1"
          pos4 = 0;
          myServo4.write(pos4);
        }
        if (command == 0x18) {   // кнопка "2"
          pos1 = pos1 - step;
          pos1 = constrain(pos1, 0, 180);
          myServo1.write(pos1);
        }
        if (command == 0x5E) {   // кнопка "3"
          pos1 = pos1 + step;
          pos1 = constrain(pos1, 0, 180);
          myServo1.write(pos1);
        }
        if (command == 0x08) {   // кнопка "4"
          pos4 = pos4 - step;
          pos4 = constrain(pos4, 0, 180);
          myServo4.write(pos4);
        }
        if (command == 0x1C) {   // кнопка "5"
          pos2 = pos2 + step;
          pos2 = constrain(pos2, 0, 180);
          myServo2.write(pos2);
        }
        if (command == 0x5A) {   // кнопка "6"
          pos3 = pos3 + step;
          pos3 = constrain(pos3, 0, 180);
          myServo3.write(pos3);
        }
        if (command == 0x42) {   // кнопка "7"
          pos4 = pos4 + step;
          pos4 = constrain(pos4, 0, 180);
          myServo4.write(pos4);
        }
        if (command == 0x52) {   // кнопка "8"
          pos2 = pos2 - step;
          pos2 = constrain(pos2, 0, 180);
          myServo2.write(pos2);
        }
        if (command == 0x4A) {   // кнопка "9"
          pos3 = pos3 - step;
          pos3 = constrain(pos3, 0, 180);
          myServo3.write(pos3);
        }
        if (command == 0x16) {   // кнопка "0"
          pos1 = 90;
          pos2 = 90;
          pos3 = 90;
          pos4 = 90;
          step = 7;
          myServo1.write(pos1);
          myServo2.write(pos2);
          myServo3.write(pos3);
          myServo4.write(pos4);
        }
        if (command == 0x15) {   // кнопка "+"
          step++;
        }
        if (command == 0x7) {   // кнопка "-"
          step--;
        }
        if (command == 0x19) {   // кнопка "100+"
          save1pos1 = pos1;
          save1pos2 = pos2;
          save1pos3 = pos3;
          save1pos4 = pos4;
        }
        if (command == 0xD) {   // кнопка "200+"
          pos1 = save1pos1;
          pos2 = save1pos2;
          pos3 = save1pos3;
          pos4 = save1pos4;

          myServo1.write(pos1);
          myServo2.write(pos2);
          myServo3.write(pos3);
          myServo4.write(pos4);
        }
        if (command == 0x44) {   // кнопка "prev"
          save2pos1 = pos1;
          save2pos2 = pos2;
          save2pos3 = pos3;
          save2pos4 = pos4;
        }
        if (command == 0x40) {   // кнопка "next"
          pos1 = save2pos1;
          pos2 = save2pos2;
          pos3 = save2pos3;
          pos4 = save2pos4;

          myServo1.write(pos1);
          myServo2.write(pos2);
          myServo3.write(pos3);
          myServo4.write(pos4);
        }
        if (command == 0x45) {   // кнопка "CM-"
          seqChoise = ((seqChoise + (maxChoises - 2)) % maxChoises) + 1;
        }
        if (command == 0x47) {   // кнопка "CM+"
          seqChoise = (seqChoise % maxChoises) + 1;
        }
        if (command == 0x46) {   // кнопка "CM (without any symbol)"
          startSequence(seqChoise);
        }
        
      }

      if (isRunning) {
        runSequence(command);
      }

    } else {
      digitalWrite(LED_PIN, LOW);
    }

    IrReceiver.resume();
    
  }
  
}

void startSequence(int num) {
  currentSequence = num;
  isRunning = true;
  stepIndex = 0;
  lastStepTime = millis();
}

void runSequence(uint8_t command) {

  if (command == 0x43) {
    isRunning = false;
    stepIndex = 0;
    return;
  }

  unsigned long now = millis();

  switch (currentSequence) {

    case 1:
      sequence1(now);
      break;

    case 2:
      sequence2(now);
      break;

    case 3:
      sequence3(now);
      break;

  }
}

void sequence1(unsigned long now) {

  switch (stepIndex) {

    case 0:
      if (now - lastStepTime >= 500) {
        pos1 = 150;
        myServo1.write(pos1);
        lastStepTime = now;
        stepIndex++;
        delay(100);
      }
      break;

    case 1:  // ждём 500 мс
      if (now - lastStepTime >= 500) {
        pos1 = 30;
        myServo1.write(pos1);
        lastStepTime = now;
        stepIndex = 0;
        delay(100);
      }
      break;

  }

}

void sequence2(unsigned long now) {

  switch (stepIndex) {

    case 0:
      if (now - lastStepTime >= 500) {
        pos2 = 150;
        myServo2.write(pos2);
        lastStepTime = now;
        stepIndex++;
        delay(100);
      }
      break;

    case 1:  // ждём 500 мс
      if (now - lastStepTime >= 500) {
        pos2 = 30;
        myServo2.write(pos2);
        lastStepTime = now;
        stepIndex = 0;
        delay(100);
      }
      break;

  }

}

void sequence3(unsigned long now) {

  switch (stepIndex) {

    case 0:
      if (now - lastStepTime >= 500) {
        pos3 = 150;
        myServo3.write(pos3);
        lastStepTime = now;
        stepIndex++;
        delay(100);
      }
      break;

    case 1:  // ждём 500 мс
      if (now - lastStepTime >= 500) {
        pos3 = 30;
        myServo3.write(pos3);
        lastStepTime = now;
        stepIndex = 0;
        delay(100);
      }
      break;

  }

}