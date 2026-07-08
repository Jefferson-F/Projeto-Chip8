#include <raylib.h>

float frequencia = 440.0f;
float amplitude = 0.3f;
float fase = 0.0f;

#define MIN(a, b) ((a) < (b) ? (a) : (b))

void AudioInputCallback(void* buffer, unsigned int frames){
    float *output = (float*)buffer;
    float sampleRate = 44100.0f;
    float increment = frequencia / sampleRate;

    for(unsigned int i = 0; i < frames; i++){
        if (fase < 0.5f){
            output[i] = amplitude;
        }
        else{
            output[i] = -amplitude;
        }
        fase += increment;
        if(fase >= 1.0f){
            fase -= 1.0f;
        }
    }
} 

int main() {
    const int screenWidth = 800;
    const int screenHeight = 450;

    InitWindow(screenWidth, screenHeight, "Gerador de Onda Quadrada");
    InitAudioDevice();
    SetAudioStreamBufferSizeDefault(4096);
    AudioStream stream = LoadAudioStream(44100, 32, 1);
    SetAudioStreamCallback(stream, AudioInputCallback);
    PlayAudioStream(stream);

    SetTargetFPS(60);

    while(!WindowShouldClose()){
        if(IsKeyDown(KEY_UP)){
            frequencia += 2.0f;
        }
        if(IsKeyDown(KEY_DOWN)){
            frequencia -= 2.0f;
        }

        BeginDrawing();
        ClearBackground(RAYWHITE);
        DrawText("Gerador de Onda Quadrada", 180, 150, 20, DARKGRAY);
        DrawText(TextFormat("Frequencia: %.2f Hz", frequencia), 240, 200, 20, DARKGRAY);
        DrawText("Use as setas [CIMA] e [BAIXO] para ajustar a frequencia", 120, 300, 20, DARKGRAY);
        EndDrawing();
    }
    StopAudioStream(stream);
    UnloadAudioStream(stream);
    CloseAudioDevice();
    CloseWindow();
   
    return 0;
}

void MoveRectangle() {
    InitWindow(640, 320, "Hello World");
    SetWindowState(FLAG_WINDOW_RESIZABLE);
    SetTargetFPS(60);
    int scale = MIN(GetScreenWidth() / 64, GetScreenHeight() / 32);
    int offset_x = (GetScreenWidth() - 64 * scale) / 2;
    int offset_y = (GetScreenHeight() - 32 * scale) / 2;
    int tela[32][64] = {0};

    while(!WindowShouldClose()){
        if(IsWindowResized()){
            scale = MIN(GetScreenWidth() / 64, GetScreenHeight() / 32);
            offset_x = (GetScreenWidth() - 64 * scale) / 2;
            offset_y = (GetScreenHeight() - 32 * scale) / 2;
        }
        for(int y = 0; y < 32; y++){
            for(int x = 0; x < 64; x++){
                tela[y][x] = GetRandomValue(0, 1);
            }
        }
        BeginDrawing();
        ClearBackground(BLACK);
        for(int y = 0; y < 32; y++){
            for(int x = 0; x < 64; x++){
                if(tela[y][x] == 1){
                    DrawRectangle(offset_x + (x * scale), 
                        offset_y + (y * scale), 1 * scale, 1 * scale,
                        RAYWHITE);
                }
            }
        }
        EndDrawing();
    }
    CloseWindow();
}