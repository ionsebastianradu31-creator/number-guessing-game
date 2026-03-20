#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Luăm datele direct
USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_INFO ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Folosim IFS corect pentru a nu lăsa spații
  IFS="|" read GAMES BEST <<< "$USER_INFO"
  echo "Welcome back, $USERNAME! You have played $GAMES games, and your best game took $BEST guesses."
fi

SECRET=$(( RANDOM % 1000 + 1 ))
TRIES=0

echo "Guess the secret number between 1 and 1000:"

while true
do
  read GUESS
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    ((TRIES++))
    if [[ $GUESS -eq $SECRET ]]
    then
      echo "You guessed it in $TRIES tries. The secret number was $SECRET. Nice job!"
      
      # Update statistici
      $PSQL "UPDATE users SET games_played = games_played + 1 WHERE username='$USERNAME'" > /dev/null
      
      # Luăm scorul actual
      CURR_BEST=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
      
      # Update best_game dacă e gol sau dacă scorul nou e mai mic
      if [[ -z $CURR_BEST || $TRIES -lt $CURR_BEST ]]
      then
        $PSQL "UPDATE users SET best_game = $TRIES WHERE username='$USERNAME'" > /dev/null
      fi
      break
    elif [[ $GUESS -gt $SECRET ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
done