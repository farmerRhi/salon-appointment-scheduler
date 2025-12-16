#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n\nWelcome to my salon.\nHow may I help you today?"


SERVICES_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  echo -e "\nThese are our services:\n"

  # Get all services
  SERVICES="$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")"
  # if no services
  if [[ -z $SERVICES ]]
  then 
    echo -e "\nThere are no services currently availale. Check back later."
  else 
    # Display services from services variable
    echo "$SERVICES" | while read SERVICE_ID BAR NAME
    do
      echo "$SERVICE_ID) $NAME"
      VALID_SERVICES="$VALID_SERVICES $SERVICE_ID"
      #echo $VALID_SERVICES
    done
    # ask which service they would like to book
    echo -e "\nWhich service would you like to book?\n$VALID_SERVICES"
    # get input
    read SERVICE_ID_SELECTED

    # check if input is a number
    if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
    then 
      # ask again
      SERVICES_MENU "That is not a valid number."
    else
      # get available services
      AVAILABLE_SERVICES=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
      # if not a valid service
      if [[ -z $AVAILABLE_SERVICES ]]
      then
        # send back to beginning
        SERVICES_MENU "That is not a valid service."
      else
        # start taking customer info
        echo -e "\nExcellent choice! You are booking the$AVAILABLE_SERVICES service.\n\nLet's start getting some of your details.\n"
        echo -e "What is your phone number?\n"
        # get customer phone number
        read CUSTOMER_PHONE
        # check if customer phone number is already in the system
        CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
        if [[ -z $CUSTOMER_NAME ]]
        then
          echo -e "\nYou're not in our system. Let's get you signed up as a customer.\nWhat's your name?"
          read CUSTOMER_NAME
          # insert into customers database
          INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
          echo -e "\nThanks '$CUSTOMER_NAME', now you're in our system."
        fi
        # get customer id
        CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
        echo -e "\nWhat time would you like to book your$AVAILABLE_SERVICES?"
        read SERVICE_TIME
        INSERT_APPOINTMENT_TIME=$($PSQL "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
        echo -e "\nI have put you down for a $(echo $AVAILABLE_SERVICES | sed -E 's/^ *| *$//g') at $SERVICE_TIME, $(echo $CUSTOMER_NAME | sed -E 's/^ *| *$//g')."
      fi
    fi
  fi
}





SERVICES_MENU