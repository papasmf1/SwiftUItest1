import SwiftUI

struct AddProductView: View {
    @ObservedObject var viewModel: ProductViewModel
    @StateObject private var categoryViewModel = CategoryViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var productName: String = ""
    @State private var productPrice: String = ""
    @State private var selectedCategoryID: Int? = nil
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                // 그라데이션 배경
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // 헤더 아이콘
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.purple]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 20)
                        
                        VStack(spacing: 20) {
                            // 제품명 입력
                            VStack(alignment: .leading, spacing: 8) {
                                Label("제품명", systemImage: "cube.fill")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                
                                TextField("제품명을 입력하세요", text: $productName)
                                    .textFieldStyle(.plain)
                                    .padding()
                                    .background(Color(.systemBackground))
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                            }
                            
                            // 가격 입력
                            VStack(alignment: .leading, spacing: 8) {
                                Label("가격", systemImage: "wonsign.circle.fill")
                                    .font(.headline)
                                    .foregroundColor(.purple)
                                
                                TextField("가격을 입력하세요", text: $productPrice)
                                    .textFieldStyle(.plain)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Color(.systemBackground))
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                            }
                            
                            // 카테고리 선택
                            VStack(alignment: .leading, spacing: 8) {
                                Label("카테고리", systemImage: "folder.fill")
                                    .font(.headline)
                                    .foregroundColor(.pink)
                                
                                Menu {
                                    Button(action: {
                                        selectedCategoryID = nil
                                    }) {
                                        Label("선택 안함", systemImage: "xmark.circle")
                                    }
                                    
                                    ForEach(categoryViewModel.categories) { category in
                                        Button(action: {
                                            selectedCategoryID = category.id
                                        }) {
                                            Label(category.name, systemImage: "folder")
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(selectedCategoryID == nil ? "선택 안함" : categoryViewModel.categories.first(where: { $0.id == selectedCategoryID })?.name ?? "선택 안함")
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .foregroundColor(.secondary)
                                    }
                                    .padding()
                                    .background(Color(.systemBackground))
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                                }
                            }
                            
                            // 저장 버튼
                            Button(action: saveProduct) {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("저장")
                                        .fontWeight(.bold)
                                }
                                .font(.title3)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: productName.isEmpty || productPrice.isEmpty ? [Color.gray, Color.gray] : [Color.blue, Color.purple]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                                .shadow(color: (productName.isEmpty || productPrice.isEmpty) ? Color.clear : Color.blue.opacity(0.3), radius: 12, x: 0, y: 6)
                            }
                            .disabled(productName.isEmpty || productPrice.isEmpty)
                            .padding(.top, 8)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("제품 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                            Text("취소")
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .alert("오류", isPresented: $showingError) {
                Button("확인", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func saveProduct() {
        guard !productName.isEmpty else {
            errorMessage = "제품명을 입력해주세요."
            showingError = true
            return
        }
        
        guard let priceValue = Decimal(string: productPrice), priceValue > 0 else {
            errorMessage = "올바른 가격을 입력해주세요."
            showingError = true
            return
        }
        
        viewModel.addProduct(name: productName, price: priceValue, categoryID: selectedCategoryID)
        dismiss()
    }
}

