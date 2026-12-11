// Test the production Win32/GDI renderer, not a duplicate scene selector.
#include "../pet_overlay.h"
#include <cstdio>

namespace {
using Pixels = std::array<COLORREF, pet::size * pet::size>;

struct Surface {
  HDC dc = CreateCompatibleDC(nullptr);
  HBITMAP image = nullptr;
  HGDIOBJ previous = nullptr;
  bool init() {
    if (!dc) return false;
    BITMAPINFO info{};
    info.bmiHeader.biSize = sizeof(info.bmiHeader);
    info.bmiHeader.biWidth = pet::size;
    info.bmiHeader.biHeight = -pet::size;
    info.bmiHeader.biPlanes = 1;
    info.bmiHeader.biBitCount = 32;
    info.bmiHeader.biCompression = BI_RGB;
    void* bits = nullptr;
    image = CreateDIBSection(dc, &info, DIB_RGB_COLORS, &bits, nullptr, 0);
    if (!image || !bits) return false;
    previous = SelectObject(dc, image);
    return previous && previous != HGDI_ERROR;
  }
  ~Surface() {
    if (previous && previous != HGDI_ERROR) SelectObject(dc, previous);
    if (image) DeleteObject(image);
    if (dc) DeleteDC(dc);
  }
  Pixels read() const {
    Pixels result{};
    for (int y = 0; y < pet::size; ++y)
      for (int x = 0; x < pet::size; ++x)
        result[y * pet::size + x] = GetPixel(dc, x, y);
    return result;
  }
};

bool check(const char* label, unsigned scene, unsigned remaining, bool wolf,
           int facing, int expectedId, bool hearts) {
  pet::ClearSky();
  pet::custom = wolf;
  pet::kind = wolf ? 3 : 0;
  pet::routine = scene;
  pet::restTicks = remaining;
  pet::dir = facing;
  Surface expected, tested;
  if (!expected.init() || !tested.init()) return false;
  const COLORREF background = RGB(255, 0, 255);
  const COLORREF heart = RGB(235, 130, 155);
  RECT bounds{0, 0, pet::size, pet::size};
  HBRUSH bg = CreateSolidBrush(background);
  FillRect(expected.dc, &bounds, bg); DeleteObject(bg);
  if (wolf) pet::DrawWolf(expected.dc, expectedId);
  else pet::DrawRetroSheep(expected.dc, expectedId);
  const auto full = expected.read();
  const auto foreground = std::count_if(full.begin(), full.end(),
      [=](auto pixel) { return pixel != background; });
  if (foreground < 300 || std::find(full.begin(), full.end(), CLR_INVALID) != full.end()) {
    std::fprintf(stderr, "%s: empty or invalid reference\n", label); return false;
  }

  // Empty companion window on purpose: the full-size pet is painted in its own frame.
  pet::skyActor = CreateWindowExW(0, L"STATIC", L"", WS_POPUP, 0, 0, 10, 10,
                                  nullptr, nullptr, GetModuleHandleW(nullptr), nullptr);
  if (!pet::skyActor) {
    std::fprintf(stderr, "%s: companion HWND could not be created\n", label); return false;
  }
  pet::skyMode = 4;
  pet::PaintFrame(tested.dc);
  auto withActor = tested.read();
  size_t decorations = 0;
  for (size_t i = 0; i < full.size(); ++i) {
    if (full[i] == withActor[i]) continue;
    if (!hearts || withActor[i] != heart) {
      std::fprintf(stderr, "%s: main sprite altered with companion\n", label);
      pet::ClearSky(); return false;
    }
    ++decorations;
  }

  // Actual companion-close handler called during pause/fullscreen. Same encounter tick.
  pet::ClearSky();
  pet::PaintFrame(tested.dc);
  const bool closedFrameMatches = tested.read() == full;
  // Also cover the mode flag surviving without a companion HWND.
  pet::skyMode = 4;
  pet::PaintFrame(tested.dc);
  const bool absentFrameMatches = tested.read() == full;
  pet::ClearSky();
  if (!closedFrameMatches || !absentFrameMatches || (hearts && decorations == 0)) {
    std::fprintf(stderr, "%s: full-size pixels or decoration gating regressed\n", label);
    return false;
  }
  std::printf("PASS %s facing=%d non-background pixels=%zu\n", label, facing, foreground);
  return true;
}
}

int main() {
  for (int facing : {-1, 1}) {
    if (!check("sheep chase", 13, 110, false, facing, 6, false) ||
        !check("sheep chase ended", 13, 40, false, facing, 30, true) ||
        !check("sheep friend", 14, 110, false, facing, 30, true) ||
        !check("black sheep scene", 33, 110, false, facing, 4, false) ||
        !check("wolf chase", 22, 110, true, facing, 2, false) ||
        !check("wolf chase ended", 22, 40, true, facing, 7, false)) return 1;
  }
  return 0;
}
