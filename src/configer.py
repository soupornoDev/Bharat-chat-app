from dotenv import load_dotenv
import os

load_dotenv()  # Load environment variables from .env file

IosevkaCharon_Regular=os.getenv("IosevkaCharon_Regular", "fonts/IosevkaCharon-Regular.ttf")
IosevkaCharon_Bold=os.getenv("IosevkaCharon-Bold", "fonts/IosevkaCharon-Bold.ttf")
IosevkaCharon_BoldItalic=os.getenv("IosevkaCharon-BoldItalic", "fonts/IosevkaCharon-BoldItalic.ttf")
IosevkaCharon_Italic=os.getenv("IosevkaCharon-Italic", "fonts/IosevkaCharon-Italic.ttf")
IosevkaCharon_Light=os.getenv("IosevkaCharon-Light", "fonts/IosevkaCharon-Light.ttf")
IosevkaCharon_LightItalic=os.getenv("IosevkaCharon-LightItalic", "fonts/IosevkaCharon-LightItalic.ttf")
IosevkaCharon_Medium=os.getenv("IosevkaCharon-Medium", "fonts/IosevkaCharon-Medium.ttf")
IosevkaCharon_MediumItalic=os.getenv("IosevkaCharon-MediumItalic", "fonts/IosevkaCharon-MediumItalic.ttf")
    