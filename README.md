# Rasterization Rendering Pipeline
래스터화 렌더링 파이프라인은 3차원 공간의 물체를 2차원 화면의 이미지로 표현하기 위한 일련의 처리 과정입니다.<br>
CPU에서 정점 데이터와 렌더링에 필요한 정보를 GPU에 전달하고, GPU에서는 정점의 좌표 변환, 래스터화, 픽셀의 색상 계산 등의 과정을 거쳐 최종 이미지를 생성합니다.<br>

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

## 3. Rasterizer (RS)
Rasterizer는 정점으로 구성된 도형을 화면의 픽셀 단위로 변환하는 단계입니다.

Vertex Shader에서 전달받은 정점 데이터를 이용하여 화면에서 도형이 차지하는 영역을 계산하고, Pixel Shader에서 사용할 데이터를 생성합니다.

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

