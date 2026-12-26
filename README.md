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
