import asyncio
from collections.abc import Awaitable, Callable
from typing import Any

import flet as ft
import httpx

from configer import (
    IosevkaCharon_Bold,
    IosevkaCharon_BoldItalic,
    IosevkaCharon_Italic,
    IosevkaCharon_Light,
    IosevkaCharon_LightItalic,
    IosevkaCharon_Medium,
    IosevkaCharon_MediumItalic,
    IosevkaCharon_Regular,
)


class SplashScreen(ft.Container):
    def __init__(
        self,
        page: ft.Page,
        prefs: ft.SharedPreferences,
        onboarding_key: str,
        on_complete: Callable[[dict[str, Any]], Awaitable[None]],
    ):
        super().__init__()
        self._host_page = page
        self.prefs = prefs
        self.onboarding_key = onboarding_key
        self.on_complete = on_complete
        self.expand = True
        self.alignment = ft.Alignment(0, 0)
        self.bgcolor = ft.Colors.SURFACE

        self.logo = ft.Image(
            src="images/logo.svg",
            width=120,
            height=120,
            fit=ft.BoxFit.CONTAIN,
        )
        self.title_text = ft.Text(
            "Bharat Chat",
            size=28,
            weight=ft.FontWeight.BOLD,
        )
        self.status_text = ft.Text(
            "Initializing...",
            size=14,
            color=ft.Colors.ON_SURFACE_VARIANT,
        )
        self.progress = ft.ProgressRing(width=28, height=28, stroke_width=3)

        self.content = ft.Column(
            controls=[
                self.logo,
                self.title_text,
                ft.Container(height=20),
                self.progress,
                self.status_text,
            ],
            alignment=ft.MainAxisAlignment.CENTER,
            horizontal_alignment=ft.CrossAxisAlignment.CENTER,
            spacing=12,
        )

    def did_mount(self):
        self._host_page.run_task(self._initialize_backend)

    async def _update_status(self, message: str):
        self.status_text.value = message
        self.update()

    async def _initialize_backend(self):
        app_data: dict[str, Any] = {
            "username": "Guest User",
            "avatar_url": None,
            "onboarding_completed": False,
        }

        # 1. Load Fonts
        self._host_page.fonts = {
            "IosevkaCharon_Regular": IosevkaCharon_Regular,
            "IosevkaCharon_Bold": IosevkaCharon_Bold,
            "IosevkaCharon_BoldItalic": IosevkaCharon_BoldItalic,
            "IosevkaCharon_Italic": IosevkaCharon_Italic,
            "IosevkaCharon_Light": IosevkaCharon_Light,
            "IosevkaCharon_LightItalic": IosevkaCharon_LightItalic,
            "IosevkaCharon_Medium": IosevkaCharon_Medium,
            "IosevkaCharon_MediumItalic": IosevkaCharon_MediumItalic,
        }
        self._host_page.theme = ft.Theme(font_family="IosevkaCharon_Regular")
        self._host_page.update()
        await asyncio.sleep(0.3)

        # 2. Check One-Time Onboarding Flag
        await self._update_status("Checking setup status...")
        completed = await self.prefs.get(self.onboarding_key)
        app_data["onboarding_completed"] = bool(completed)

        # 3. Fetch Profile & Image from API
        await self._update_status("Fetching profile data...")
        try:
            async with httpx.AsyncClient(timeout=10.0) as client:
                resp = await client.get("https://api.github.com/users/octocat")
                resp.raise_for_status()
                user_json = resp.json()

                app_data["username"] = user_json.get("name") or user_json.get("login")
                app_data["avatar_url"] = user_json.get("avatar_url")
        except Exception as e:
            print(f"API Error: {e}")

        # 4. Finalize
        await self._update_status("Preparing workspace...")
        await asyncio.sleep(0.4)
        await self.on_complete(app_data)