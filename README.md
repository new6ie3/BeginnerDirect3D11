# Rasterization Rendering Pipeline
렌더링 파이프라인은 3차원 공간의 물체를 2차원 화면의 이미지로 표현하기 위한 일련의 처리 과정입니다.<br>
현실 세계의 물체는 가로, 세로, 높이를 가진 3차원 형태이지만, 우리가 사용하는 모니터는 수많은 픽셀로 구성된 2차원 화면입니다.<br>
3차원 공간의 물체를 모니터에 표현하기 위해서는 물체를 바라보는 시점을 기준으로 2차원 화면에 투영하고, 화면에서 물체가 차지하는 픽셀 영역과 각 픽셀의 색상을 결정해야 합니다.<br>
이때 화면에 투영된 도형이 어떤 픽셀 영역을 차지하는지 결정하는 과정을 **래스터화**라고 합니다.<br>
이 래스터화를 기반으로 정점의 좌표 변환부터 픽셀의 색상 계산, 최종 이미지 출력까지 수행하는 일련의 처리 과정을 **래스터화 렌더링 파이프라인**이라고 합니다.

## CPU와 GPU
우리가 알고 있는 CPU는 컴퓨터의 전반적인 연산과 프로그램의 실행을 담당하는 장치입니다.<br>
상대적으로 적은 수의 고성능 코어를 가지고 있으며, 복잡한 연산과 조건 분기 등의 처리에 적합합니다.<br>
저는 **'그렇다면 이 똑똑한 CPU를 사용해서 모든 물체를 출력하면 안되는 것일까?'** 라는 생각을 하게 되었습니다.<br>
저는 아래 영상을 참고하면서 CPU와 GPU의 연산 처리 방식의 차이를 직관적으로 이해하는 데 도움이 되었습니다.<br>
https://www.youtube.com/shorts/vGWoV-8lteA
<br>

CPU만으로도 렌더링을 수행할 수 있지만, 실시간 렌더링에서는 수많은 정점과 픽셀에 대한 연산을 반복적으로 수행해야 합니다.<br>
CPU의 구조는 이러한 대량의 연산을 병렬로 처리하는 데 상대적으로 비효율적입니다.<br>

GPU는 그래픽 처리에 특화된 연산 장치입니다.<br>
CPU와 달리 다수의 연산 유닛을 가지고 있으며, 동일하거나 유사한 연산을 대량으로 병렬 처리하는 데 적합합니다.<br>
CPU와 GPU의 차이를 쉽게 이해하기 위해 CPU를 소수의 교수님, GPU를 다수의 학생에 비유해 보겠습니다.<br>
**만약 종이학 100만 개를 접어야 한다면 어느 쪽이 더 빠르게 작업을 끝낼 수 있을까요?**
교수님 한 명이 학생 한 명보다 종이학을 빠르게 접을 수 있더라도, 수많은 학생이 동시에 종이학을 접는다면 전체 작업은 학생들이 더 빠르게 끝낼 수 있습니다.<br>
이처럼 복잡한 문제를 해결하는 데에는 CPU가 적합하지만, 단순하고 유사한 연산을 대량으로 처리하는 데에는 GPU가 적합합니다.<br>

그래픽스에서는 수많은 정점의 좌표를 변환하고 픽셀의 색상을 계산해야 하므로, 병렬 연산에 특화된 GPU를 활용하여 렌더링을 수행합니다.<br>

CPU에서는 정점 데이터와 렌더링에 필요한 리소스를 준비하고 GPU에 렌더링 명령을 전달합니다.<br>
GPU에서는 정점의 좌표 변환, 래스터화, 픽셀의 색상 계산 등의 과정을 거쳐 최종 이미지를 생성합니다.<br>

## DirectX11
그렇다면 CPU에서 GPU로 데이터를 전달하고 렌더링 명령을 내리기 위해서는 어떻게 해야 할까요?<br>
DirectX는 그래픽스, 사운드 등 멀티미디어 처리를 위한 API의 집합이며, 그중 Direct3D는 그래픽 처리를 담당하는 API입니다.<br>
Direct3D 11을 사용하면 GPU가 사용할 그래픽 리소스를 생성하고, 렌더링 파이프라인의 상태를 설정하며 GPU에 렌더링 명령을 전달할 수 있습니다.<br>
Direct3D 11에서는 그래픽 리소스의 생성, 렌더링 명령의 전달, 화면 출력을 위해 Device, DeviceContext, Swap Chain을 사용합니다.<br>

<p align="center">
  <img src="./Image/Dx11.png" width="600">
</p>


Device (ID3D11Device)<br>
Vertex Buffer, Index Buffer, Constant Buffer, Texture, Shader 등 렌더링에 필요한 그래픽 리소스를 생성합니다.<br>

DeviceContext (ID3D11DeviceContext)<br>
생성된 그래픽 리소스를 렌더링 파이프라인에 바인딩하고, 각 단계의 상태를 설정하며 GPU에 렌더링 명령을 전달합니다.<br>

Swap Chain (IDXGISwapChain)<br>
화면 출력에 사용되는 버퍼를 관리하며, Present() 함수를 통해 렌더링 결과를 화면에 표시하도록 요청합니다.<br>

Device를 통해 렌더링에 필요한 리소스를 생성하고, DeviceContext를 통해 GPU가 렌더링을 수행하도록 명령을 전달합니다.<br>
이후 Swap Chain을 통해 렌더링 결과를 화면에 출력합니다.<br>

## Rendering PipeLine
파이프라인(Pipeline)은 하나의 작업을 여러 단계로 나누고, 각 단계의 처리 결과를 다음 단계로 전달하는 작업 처리 구조입니다.<br>
3차원 물체를 2차원 화면에 출력하기 위해서는 정점의 좌표 변환, 래스터화, 픽셀의 색상 계산 등 다양한 연산이 필요합니다.<br>
이러한 연산을 하나의 단계에서 모두 처리하는 것이 아니라, 각 단계에 역할을 부여하고 이전 단계에서 처리된 데이터를 다음 단계로 전달하는 방식으로 렌더링을 수행합니다.<br>
Direct3D 11의 렌더링 파이프라인에서 기본적으로 사용되는 주요 단계입니다.<br>

- Input Assembler : 정점 데이터를 읽고 기본 도형 구성
- Vertex Shader : 정점의 좌표 변환 및 연산
- Rasterizer : 도형이 차지하는 화면 영역 결정 및 데이터 보간
- Pixel Shader : 텍스처 및 조명 연산을 통한 색상 계산
- Output Merger : 앞뒤 깊이 검사, 최종 결과 저장

## 1. Input Assembler (IA)
Input Assembler는 GPU 메모리에 저장된 정점 데이터를 읽어 렌더링에 필요한 기본 도형(선 or 삼각형)을 구성하는 단계입니다.<br>
3차원 공간의 물체는 여러 개의 정점으로 구성되어 있습니다. Input Assembler는 정점 데이터의 구조와 정점을 연결하는 방식을 참조하여 점, 선, 삼각형 등의 기본 도형을 구성합니다.<br>

<p align="center">
  <img src="./Image/Dx1102.png" width="600">
</p>

Vertex Buffer에서 정점 데이터를 가져오고, Index Buffer를 사용하는 경우 인덱스를 참조하여 정점을 조합합니다.
- Vertex Buffer : 정점의 위치, 색상, UV, 법선 등의 데이터 저장
- Index Buffer : 정점을 참조하는 인덱스 데이터 저장
- Input Layout : 정점 데이터의 구조와 형식 정의
- Primitive Topology : 정점을 점, 선, 삼각형 등으로 구성하는 방식 지정

구성된 정점 데이터는 Vertex Shader 단계로 전달됩니다.

## 2. Vertex Shader (VS)
Vertex Shader는 입력받은 각각의 정점에 대해 연산을 수행하는 단계입니다.
물체를 구성하는 정점은 물체 자체를 기준으로 하는 로컬 공간의 좌표를 가지고 있습니다. 
이러한 좌표를 화면에 표현하기 위해 Model, View, Projection 행렬을 이용하여 좌표를 변환합니다.

Model, View, Projection 행렬을 이용하여 정점의 좌표를 변환합니다.
- Model Matrix : 로컬 공간에서 월드 공간으로 변환
- View Matrix : 월드 공간에서 카메라 기준의 뷰 공간으로 변환
- Projection Matrix : 뷰 공간에서 클립 공간으로 변환
좌표 변환뿐만 아니라 이후 단계에서 사용할 색상, UV, 법선 벡터 등의 데이터도 전달합니다.

## 3. Rasterizer (RS)
Rasterizer는 정점으로 구성된 도형을 화면의 픽셀 단위로 변환하는 단계입니다.
Vertex Shader에서 전달받은 정점 데이터를 이용하여 화면에서 도형이 차지하는 영역을 계산하고, Pixel Shader에서 사용할 데이터를 생성합니다.

<p align="center">
  <img src="./Image/Dx11RS.png" width="600">
</p>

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

<p align="center">
  <img src="./Image/Dx11OM.png" width="600">
</p>

- Depth Test : 물체의 깊이를 비교하여 가려진 픽셀을 제거합니다.
- Stencil Test : 스텐실 값을 이용하여 렌더링 여부를 결정합니다.
- Blending : 기존 픽셀과 새로운 픽셀의 색상을 혼합합니다.
- Render Target : 최종 렌더링 결과를 저장합니다.

최종적으로 렌더링 결과를 백 버퍼에 저장하고, Swap Chain의 Present() 함수를 호출하여 화면에 출력합니다.

