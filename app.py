import logging
import requests
import os
from fastapi import FastAPI
from azure.identity import (
    DefaultAzureCredential,
)
from azure.keyvault.secrets import SecretClient

app = FastAPI()


@app.get("/")
async def home():
    return "works"



if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
