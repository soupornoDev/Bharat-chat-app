from typing import Any
import flet as ft

from onboarding import OnboardingView
from splash import SplashScreen

ONBOARDING_KEY = "bharat_chat.onboarding_completed.v1"


def main(page: ft.Page):
    page.title = "Bharat Chat"
    page.window.width = 450
    page.window.height = 750
    page.padding = 0

    prefs = ft.SharedPreferences()

    async def show_main_page(app_data: dict[str, Any]):
        page.controls.clear()
        page.padding = 20

        avatar = (
            ft.CircleAvatar(
                foreground_image_src=app_data["avatar_url"],
                radius=40,
            )
            if app_data.get("avatar_url")
            else ft.CircleAvatar(content=ft.Icon(ft.Icons.PERSON), radius=40)
        )

        main_view = ft.Column(
            controls=[
                ft.Row(
                    controls=[
                        avatar,
                        ft.Column(
                            controls=[
                                ft.Text("Welcome back,", size=14),
                                ft.Text(
                                    app_data.get("username") or "User",
                                    size=22,
                                    weight=ft.FontWeight.BOLD,
                                ),
                            ],
                            spacing=2,
                        ),
                    ],
                    spacing=16,
                ),
                ft.Divider(height=30),
                ft.Text("Bharat Chat Main Page", size=18, weight=ft.FontWeight.W_600),
            ],
            expand=True,
        )

        page.add(main_view)
        page.update()

    async def show_onboarding(app_data: dict[str, Any]):
        async def on_onboarding_done():
            # Onboarding শেষ হলে সরাসরি Main Page-এ চলে যাবে
            await show_main_page(app_data)

        page.controls.clear()
        page.padding = 0
        page.add(
            OnboardingView(
                prefs=prefs,
                storage_key=ONBOARDING_KEY,
                on_finished=on_onboarding_done,
            )
        )
        page.update()

    async def on_splash_complete(app_data: dict[str, Any]):
        # First-time কিনা তা চেক করা হচ্ছে
        is_completed = await prefs.get(ONBOARDING_KEY)

        if not is_completed:
            # First time -> Onboarding দেখাবে
            await show_onboarding(app_data)
        else:
            # Returning user -> সরাসরি Main Page-এ যাবে
            await show_main_page(app_data)

    # অ্যাপ শুরুতে Splash Screen লোড হবে
    page.add(
        SplashScreen(
            page=page,
            prefs=prefs,
            onboarding_key=ONBOARDING_KEY,
            on_complete=on_splash_complete,
        )
    )


if __name__ == "__main__":
    ft.run(main, assets_dir="assets")