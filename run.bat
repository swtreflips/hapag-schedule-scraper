@echo off
:: Activate the Anaconda/Miniconda environment
:: Tries common install locations. Edit CONDA_PATH below if yours differs.

if exist "%USERPROFILE%\anaconda3\Scripts\activate.bat" (
    call "%USERPROFILE%\anaconda3\Scripts\activate.bat" schedules
) else if exist "%USERPROFILE%\miniconda3\Scripts\activate.bat" (
    call "%USERPROFILE%\miniconda3\Scripts\activate.bat" schedules
) else (
    echo ERROR: Could not find Anaconda or Miniconda.
    echo Edit run.bat and set the path to your Anaconda install directory.
    pause
    exit /b 1
)

:: Change to repo root (where this file lives)
cd /d "%~dp0"

:: Run the scraper
python src\main.py
pause
