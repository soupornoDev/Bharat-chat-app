from collections.abc import Awaitable, Callable
from typing import TypedDict
import flet as ft


class OnboardingSlide(TypedDict):
    icon: ft.IconData
    title: str
    desc: str


class OnboardingView(ft.Container):
    def __init__(
        self,
        prefs: ft.SharedPreferences,
        storage_key: str,
        on_finished: Callable[[], Awaitable[None]],
    ):
        super().__init__()
        self.prefs = prefs
        self.storage_key = storage_key
        self.on_finished = on_finished
        self._completion_started = False
        self.expand = True
        self.padding = 24
        self.bgcolor = ft.Colors.SURFACE

        self.slides: list[OnboardingSlide] = [
            {
                "icon": ft.Icons.CHAT_BUBBLE_ROUNDED,
                "title": "Welcome to Bharat Chat",
                "desc": "Fast, clean messaging designed for everyday conversations.",
            },
            {
                "icon": ft.Icons.LOCK_ROUNDED,
                "title": "Private & Reliable",
                "desc": "Your chats stay responsive even when network conditions fluctuate.",
            },
            {
                "icon": ft.Icons.PERSON_ADD_ALT_1_ROUNDED,
                "title": "Ready to Connect",
                "desc": "Set up your profile once and jump straight into your workspace.",
            },
        ]
        self.current_index = 0

        self.icon_box = ft.Container(
            content=ft.Icon(self.slides[0]["icon"], size=72, color=ft.Colors.PRIMARY),
            width=130,
            height=130,
            border_radius=65,
            bgcolor=ft.Colors.PRIMARY_CONTAINER,
            alignment=ft.Alignment(0, 0),
        )
        self.title_control = ft.Text(
            self.slides[0]["title"],
            size=26,
            weight=ft.FontWeight.BOLD,
            text_align=ft.TextAlign.CENTER,
        )
        self.desc_control = ft.Text(
            self.slides[0]["desc"],
            size=15,
            color=ft.Colors.ON_SURFACE_VARIANT,
            text_align=ft.TextAlign.CENTER,
        )

        self.dots_row = ft.Row(
            controls=self._build_dots(),
            alignment=ft.MainAxisAlignment.CENTER,
            spacing=8,
        )

        self.skip_btn = ft.TextButton("Skip", on_click=self._on_skip_click)
        self.next_label = ft.Text("Next")
        self.next_btn = ft.FilledButton(
            content=self.next_label, on_click=self._on_next_click
        )

        self.content = ft.Column(
            controls=[
                ft.Row(
                    controls=[ft.Container(expand=True), self.skip_btn],
                ),
                ft.Column(
                    controls=[
                        self.icon_box,
                        ft.Container(height=16),
                        self.title_control,
                        self.desc_control,
                        ft.Container(height=20),
                        self.dots_row,
                    ],
                    alignment=ft.MainAxisAlignment.CENTER,
                    horizontal_alignment=ft.CrossAxisAlignment.CENTER,
                    spacing=10,
                    expand=True,
                ),
                ft.Row(
                    controls=[self.next_btn],
                    alignment=ft.MainAxisAlignment.END,
                ),
            ],
            expand=True,
        )

    def _build_dots(self) -> list[ft.Control]:
        dots: list[ft.Control] = []
        for idx in range(len(self.slides)):
            active = idx == self.current_index
            dots.append(
                ft.Container(
                    width=22 if active else 8,
                    height=8,
                    border_radius=4,
                    bgcolor=ft.Colors.PRIMARY if active else ft.Colors.OUTLINE_VARIANT,
                )
            )
        return dots

    def _render_slide(self):
        slide = self.slides[self.current_index]
        self.icon_box.content = ft.Icon(
            slide["icon"], size=72, color=ft.Colors.PRIMARY
        )
        self.title_control.value = slide["title"]
        self.desc_control.value = slide["desc"]
        self.dots_row.controls = self._build_dots()

        is_last = self.current_index == len(self.slides) - 1
        self.next_label.value = "Get Started" if is_last else "Next"
        self.skip_btn.visible = not is_last
        self.update()

    async def _complete_onboarding(self):
        if self._completion_started:
            return

        self._completion_started = True
        # Persist one-time completion in production
        try:
            await self.prefs.set(self.storage_key, True)
            await self.on_finished()
        except Exception:
            self._completion_started = False
            raise

    async def _on_skip_click(self):
        await self._complete_onboarding()

    async def _on_next_click(self):
        if self.current_index < len(self.slides) - 1:
            self.current_index += 1
            self._render_slide()
        else:
            await self._complete_onboarding()