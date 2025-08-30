#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t -A -F, -c"
echo -e "\n~~~~~ MY SALON ~~~~~"


SERVICE_MENU() {
  # Muestra el mensaje de bienvenida o de error según el caso
  if [[ $1 ]]
  then
    echo -e "\nI could not find that service. What would you like today?"
  else
    echo -e "\nWelcome to My Salon, how can I help you?"
  fi

  # Obtiene y muestra los servicios
  SERVICES=$($PSQL "SELECT service_id, TRIM(name) FROM services ORDER BY service_id")
  echo "$SERVICES" | while IFS=',' read -r SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # Lee la selección del usuario
  read SERVICE_ID_SELECTED
  
  # Verifica si el servicio existe
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  # Si el servicio no existe, vuelve a mostrar el menú
  if [[ -z $SERVICE_NAME ]]
  then
    SERVICE_MENU "restart"
  fi
}

SERVICE_MENU

echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

# Check if customer exists
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

# If customer does not exist
if [[ -z $CUSTOMER_NAME ]]
then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  # Insert new customer
  INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
fi

echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# Get customer_id
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

# Insert a new appointment
INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

# Final message to the user
echo -e "\nI have put you down for a $(echo $SERVICE_NAME | sed -r 's/^ *| *$//g') at $SERVICE_TIME, $(echo $CUSTOMER_NAME | sed -r 's/^ *| *$//g')."