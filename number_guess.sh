#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

CHECK_USERNAME_DATA=$($PSQL "SELECT username FROM usernames WHERE username = '$USERNAME'")

if [[ -z $CHECK_USERNAME_DATA ]]
then
  INSERT_USERNAME_DATA=$($PSQL "INSERT INTO usernames(username) VALUES('$USERNAME')")
  CHECK_USERNAME_DATA=$($PSQL "SELECT username FROM usernames WHERE username = '$USERNAME'")
  CHECK_USERNAME_ID=$($PSQL "SELECT username_id FROM usernames WHERE username = '$USERNAME'")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  CHECK_USERNAME_ID=$($PSQL "SELECT username_id FROM usernames WHERE username = '$USERNAME'")
  GAMES_PLAYED=$($PSQL "SELECT COUNT(game_id) FROM games WHERE username_id = '$CHECK_USERNAME_ID'")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games where username_id = '$CHECK_USERNAME_ID'")
  echo "Welcome back, $CHECK_USERNAME_DATA! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"

SECRET_NUMBER=$(($RANDOM % 1000 + 1))
GUESS=0
NUMBER_OF_GUESS=1

#just to make our lives easier, we echo the secret number. lols.
echo $SECRET_NUMBER

#this is the loop that will keep on going until the user gets the right number
while [[ $GUESS -ne $SECRET_NUMBER ]]
do
  read GUESS
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo -e "That is not an integer, guess again:"
    #Incrementing the Number of Guesses
    (( NUMBER_OF_GUESS++ ))
  elif [[ $GUESS -lt $SECRET_NUMBER ]]
    then
    echo -e "It's higher than that, guess again:"
    #Incrementing the Number of Guesses
    (( NUMBER_OF_GUESS++ ))
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
    echo -e "It's lower than that, guess again:"
    #Incrementing the Number of Guesses
    (( NUMBER_OF_GUESS++ ))
  else
    echo -e "You guessed it in $NUMBER_OF_GUESS tries. The secret number was $SECRET_NUMBER. Nice job!"
    INSERT_GAME_DATA=$($PSQL "INSERT INTO games(username_id, guesses, secret_number) VALUES($CHECK_USERNAME_ID, $NUMBER_OF_GUESS, '$SECRET_NUMBER')")
  fi
done
