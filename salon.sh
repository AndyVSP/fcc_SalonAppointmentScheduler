#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon -t -c"

echo -e "\n~~~~~ APPOINTMENT BOOKER ~~~~~\n"

SERVICES_MENU() {
  if [[ $1 ]]
  then 
    echo -e "\n$1"
  fi

  echo -e "\nWelcome, here are the services we offer"
  SERVICES=$($PSQL "SELECT * FROM services;")
  echo "$SERVICES" | while read SERVICE_ID BAR SERVICE
  do
    echo "$SERVICE_ID) $SERVICE"
  done

  read SERVICE_ID_SELECTED
  VALID_ID=$($PSQL "SELECT * FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
  if [[ -z $VALID_ID ]]
  then
    SERVICES_MENU "Please enter a valid option"
  else
    echo -e "\nEnter your phone number"
    read CUSTOMER_PHONE
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")
    if [[ -z $CUSTOMER_NAME ]]
    then
      echo -e "\nEnter your name"
      read CUSTOMER_NAME
      INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME','$CUSTOMER_PHONE');")
    else
      echo -e "\nWelcome back $CUSTOMER_NAME"
    fi

    echo -e "\n At what time would you like your appintment"
    #while true
    #do
    read SERVICE_TIME
    #SERVICE_TIME_BOOKED=$($PSQL "SELECT time from appointments WHERE service_id = $SERVICE_ID_SELECTED AND time = '$SERVICE_TIME';")
      #if [[ -z $SERVICE_TIME_BOOKED ]]
      #then
        #break
      #else
        #echo "Sorry that time slot is taken, please select another time"
      #fi
    #done
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE TRIM(name)=TRIM('$CUSTOMER_NAME');")
    SERVICE=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
    INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
    if [[ $INSERT_APPOINTMENT_RESULT == "INSERT 0 1" ]]
    then
      echo "I have put you down for a $SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."
    fi


  fi

}







SERVICES_MENU