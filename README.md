# 제품 관리 앱

Swift와 SwiftUI를 사용하여 제품 데이터를 관리하는 iOS 앱입니다.

## 기능

### 제품 관리
- 제품 추가 (prodID는 자동 증가, 카테고리 선택 가능)
- 제품 목록 조회 (카테고리명 표시)
- 제품 수정 (카테고리 변경 가능)
- 제품 삭제

### 카테고리 관리
- 카테고리 추가 (categoryID는 자동 증가)
- 카테고리 목록 조회
- 카테고리 수정
- 카테고리 삭제

### 기타
- 탭뷰를 통한 화면 전환
- MVVM 패턴 적용
- SQLite 데이터베이스 사용 (FMDB)

## 프로젝트 구조

```
workIOS2/
├── Product.swift              # Model: 제품 데이터 모델
├── ProductDataStore.swift     # 데이터 저장소 (SQLite + FMDB)
├── ProductViewModel.swift     # ViewModel: 비즈니스 로직
├── ProductListView.swift      # View: 제품 목록 화면
├── AddProductView.swift       # View: 제품 추가 화면
├── EditProductView.swift      # View: 제품 수정 화면
├── Category.swift             # Model: 카테고리 데이터 모델
├── CategoryDataStore.swift    # 데이터 저장소 (SQLite + FMDB)
├── CategoryViewModel.swift    # ViewModel: 비즈니스 로직
├── CategoryListView.swift     # View: 카테고리 목록 화면 (입력/수정/삭제)
├── ProductApp.swift           # App 진입점 (TabView 포함)
└── Package.swift              # Swift Package 의존성 설정
```

## 데이터베이스 스키마

### Products 테이블
- `prodID` (INTEGER): 자동 증가, Primary Key
- `prodName` (TEXT): 제품명
- `prodPrice` (REAL): 제품 가격
- `categoryID` (INTEGER): 카테고리 ID (옵셔널, 외래키)

### Categories 테이블
- `categoryID` (INTEGER): 자동 증가, Primary Key
- `categoryName` (TEXT): 카테고리명

## 의존성

- **FMDB**: SQLite를 감싸는 Objective-C 라이브러리
  - GitHub: https://github.com/ccgus/fmdb
  - Swift Package Manager를 통해 추가

## 사용 방법

### Xcode 프로젝트 설정

1. Xcode에서 새 iOS App 프로젝트 생성
2. File > Add Package Dependencies... 선택
3. 다음 URL 추가: `https://github.com/ccgus/fmdb.git`
4. Version: 2.7.7 이상 선택
5. 생성된 Swift 파일들을 프로젝트에 추가
6. 앱 실행 후 하단 탭바에서 "제품" 또는 "카테고리" 탭 선택
7. 제품 탭: "+" 버튼으로 제품 추가, 탭으로 수정, 스와이프로 삭제
8. 카테고리 탭: 상단 입력란에 카테고리명 입력 후 "추가" 버튼, 탭으로 수정, 스와이프로 삭제

### Swift Package Manager 사용 시

```bash
swift package resolve
swift build
```

## MVVM 패턴

- **Model**: `Product`, `Category` - 데이터 구조 정의
- **View**: `ProductListView`, `AddProductView`, `EditProductView`, `CategoryListView` - UI 구성
- **ViewModel**: `ProductViewModel`, `CategoryViewModel` - 비즈니스 로직 및 데이터 관리
- **DataStore**: `ProductDataStore`, `CategoryDataStore` - SQLite 데이터베이스 접근 계층

## 데이터 저장

데이터는 앱의 Documents 디렉토리에 `products.db` 파일로 저장됩니다.
SQLite 데이터베이스를 사용하여 영구 저장되며, 앱을 재시작해도 데이터가 유지됩니다.

