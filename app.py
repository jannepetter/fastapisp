import logging
import requests
import os
from fastapi import FastAPI, HTTPException
from azure.identity import (
    DefaultAzureCredential,
)
from azure.keyvault.secrets import SecretClient

app = FastAPI()


@app.get("/")
async def home():
    return "works"



@app.get("/content")
def get_content():

    raise HTTPException(
        status_code=501,
        detail="This endpoint is not implemented yet."
    )
    with open("content.txt", "r", encoding="utf-8") as file:
        content = file.read()

    return {"content": content}

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
