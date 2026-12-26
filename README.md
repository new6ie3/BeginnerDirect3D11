# Rasterization Rendering Pipeline
래스터화 렌더링 파이프라인은 3차원 공간의 물체를 2차원 화면의 이미지로 표현하기 위한 일련의 처리 과정입니다.<br>

## CPU와 GPU
CPU는 컴퓨터의 전반적인 연산과 프로그램의 실행을 담당하는 장치입니다.<br>
상대적으로 적은 수의 고성능 코어를 가지고 있으며, 복잡한 연산과 조건 분기 등의 처리에 적합합니다.<br>
'그렇다면 이 똑똑한 CPU를 사용해서 모든 물체를 출력하면 안되는 것일까?' 라는 생각을 하게 되었습니다.
아래 영상은 CPU와 GPU의 연산 처리 방식의 차이를 직관적으로 이해하는 데 도움이 되었습니다.<br>
https://www.youtube.com/shorts/vGWoV-8lteA

CPU만으로도 렌더링을 수행할 수 있지만, 실시간 렌더링에서는 수많은 정점과 픽셀에 대한 연산을 반복적으로 수행해야 합니다.<br>
이러한 대량의 연산을 효율적으로 처리하기 위해 GPU를 사용합니다.<br>

GPU는 그래픽 처리에 특화된 연산 장치입니다.<br>
다수의 연산 유닛을 가지고 있으며, 동일하거나 유사한 연산을 대량으로 병렬 처리하는 데 적합합니다.<br>

그래픽스에서는 수많은 정점의 좌표를 변환하고 픽셀의 색상을 계산해야 하므로, 병렬 연산에 특화된 GPU를 활용하여 렌더링을 수행합니다.<br>

CPU에서는 정점 데이터와 렌더링에 필요한 리소스를 준비하고 GPU에 렌더링 명령을 전달합니다.<br>
GPU에서는 정점의 좌표 변환, 래스터화, 픽셀의 색상 계산 등의 과정을 거쳐 최종 이미지를 생성합니다.<br>

## DirectX11
DirectX11의 Direct3D API를 통해 CPU에서 GPU가 사용할 그래픽 리소스를 생성하고 렌더링 명령을 전달할 수 있습니다.<br>
CPU에서 정점 데이터와 렌더링에 필요한 정보를 GPU에 전달하고, GPU에서는 정점의 좌표 변환, 래스터화, 픽셀의 색상 계산 등의 과정을 거쳐 최종 이미지를 생성합니다.<br>
DirectX11에서는 그래픽 리소스의 생성, 렌더링 명령의 전달, 화면 출력을 위해 Device, DeviceContext, Swap Chain을 사용합니다.
그래픽 리소스를 생성하는 Device와 렌더링 파이프라인의 상태를 설정하고 GPU에 렌더링 명령을 전달하는 인터페이스인 DeviceContext가 있습니다.

Device : Vertex Buffer, Index Buffer, Constant Buffer, Texture, Shader 등의 그래픽 리소스를 생성합니다.
DeviceContext : 그래픽 리소스를 렌더링 파이프라인에 셋팅하고, 파이프라인의 상태를 설정하며 GPU에 렌더링 명령을 전달합니다.
SwapChain : 화면 출력에 사용되는 버퍼를 관리하며, Present() 함수를 통해 렌더링 결과를 화면에 출력합니다.

## 1. Input Assembler (IA)
Input Assembler는 GPU 메모리에 저장된 정점 데이터를 읽어 렌더링에 필요한 기본 도형(선 or 삼각형)을 구성하는 단계입니다.

Vertex Buffer에서 정점 데이터를 가져오고, Index Buffer를 사용하는 경우 인덱스를 참조하여 정점을 조합합니다.
- Vertex Buffer : 정점의 위치, 색상, UV, 법선 등의 데이터
- Index Buffer : 정점을 참조하는 인덱스 데이터
- Input Layout : 정점 데이터의 구조와 형식 정의
- Primitive Topology : 정점을 점, 선, 삼각형 등으로 구성하는 방식

## 2. Vertex Shader (VS)
Vertex Shader는 입력받은 각각의 정점에 대해 연산을 수행하는 단계입니다.

Model, View, Projection 행렬을 이용하여 정점의 좌표를 변환합니다.
- Model Matrix : 로컬 공간에서 월드 공간으로 변환
- View Matrix : 월드 공간에서 카메라 기준의 뷰 공간으로 변환
- Projection Matrix : 뷰 공간에서 클립 공간으로 변환
좌표 변환뿐만 아니라 이후 단계에서 사용할 색상, UV, 법선 벡터 등의 데이터도 전달합니다.

## 3. Rasterizer (RS)
Rasterizer는 정점으로 구성된 도형을 화면의 픽셀 단위로 변환하는 단계입니다.

Vertex Shader에서 전달받은 정점 데이터를 이용하여 화면에서 도형이 차지하는 영역을 계산하고, Pixel Shader에서 사용할 데이터를 생성합니다.

Clipping : 카메라의 가시 영역을 벗어난 도형을 잘라내는 과정
Perspective Divide : 좌표를 w로 나누어 NDC 좌표로 변환
Viewport Transform : NDC 좌표를 화면 좌표로 변환
Culling : 설정에 따라 도형의 앞면 또는 뒷면을 제거
Rasterization : 도형이 차지하는 픽셀 영역을 계
Interpolation : 정점 사이의 색상, UV, 법선 등의 데이터를 보간

## 4. Pixel Shader(PS)
Pixel Shader는 Rasterizer에서 전달받은 데이터를 이용하여 픽셀의 색상을 계산하는 단계입니다.

텍스처 좌표를 이용한 텍스처 샘플링, 광원과 법선 벡터를 이용한 조명 연산 등을 수행합니다.

## 5. OutPut Merger(OM)
Output Merger는 렌더링 파이프라인의 마지막 단계로, Pixel Shader에서 계산된 색상과 기존 렌더 타겟의 데이터를 이용하여 최종 출력 결과를 결정합니다.
- Depth Test : 물체의 깊이를 비교하여 가려진 픽셀을 제거합니다.
- Stencil Test : 스텐실 값을 이용하여 렌더링 여부를 결정합니다.
- Blending : 기존 픽셀과 새로운 픽셀의 색상을 혼합합니다.
- Render Target : 최종 렌더링 결과를 저장합니다.

최종적으로 렌더링 결과를 백 버퍼에 저장하고, Swap Chain의 Present() 함수를 호출하여 화면에 출력합니다.

