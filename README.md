The server for the game is already hosted remotely.
Just run the release build or go to https://markoovka.itch.io/nordeus-challenge-game for a web version
## If you want to use your own local server:

### Start local server
To start the server run:
```bash
cd server
python3 -m venv venv
venv/bin/pip install -r requirements.txt
venv/bin/python app.py
```

After that, the game should connect to your server on 127.0.0.1:8765.
