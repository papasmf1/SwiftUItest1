import SwiftUI

struct CategoryListView: View {
    @StateObject private var viewModel = CategoryViewModel()
    @State private var newCategoryName: String = ""
    @State private var selectedCategory: Category?
    @State private var showingEditCategory = false
    @State private var editingCategoryName: String = ""
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                // 그라데이션 배경
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.1), Color.pink.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 입력 섹션
                    VStack(spacing: 16) {
                        HStack(spacing: 12) {
                            HStack {
                                Image(systemName: "folder.badge.plus")
                                    .foregroundColor(.purple)
                                    .font(.title3)
                                
                                TextField("카테고리명 입력", text: $newCategoryName)
                                    .onSubmit {
                                        addCategory()
                                    }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                            
                            Button(action: addCategory) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("추가")
                                }
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 14)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: newCategoryName.isEmpty ? [Color.gray, Color.gray] : [Color.purple, Color.pink]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                                .shadow(color: newCategoryName.isEmpty ? Color.clear : Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .disabled(newCategoryName.isEmpty)
                            .animation(.easeInOut, value: newCategoryName.isEmpty)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 16)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 0)
                            .fill(Color(.systemBackground).opacity(0.8))
                            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
                    )
                    
                    // 리스트 섹션
                    if viewModel.categories.isEmpty {
                        Spacer()
                        VStack(spacing: 20) {
                            Image(systemName: "folder.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.purple.opacity(0.5))
                            Text("카테고리가 없습니다")
                                .font(.title2)
                                .foregroundColor(.secondary)
                            Text("위 입력란에 카테고리명을 입력하세요")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.categories) { category in
                                    CategoryRowView(category: category)
                                        .onTapGesture {
                                            selectedCategory = category
                                            editingCategoryName = category.name
                                            showingEditCategory = true
                                        }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                            Button(role: .destructive) {
                                                withAnimation {
                                                    viewModel.deleteCategory(category: category)
                                                }
                                            } label: {
                                                Label("삭제", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("카테고리 관리")
            .navigationBarTitleDisplayMode(.large)
            .alert("오류", isPresented: $showingError) {
                Button("확인", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .alert("카테고리 수정", isPresented: $showingEditCategory) {
                TextField("카테고리명", text: $editingCategoryName)
                Button("취소", role: .cancel) {
                    selectedCategory = nil
                }
                Button("수정") {
                    if let category = selectedCategory {
                        updateCategory(category: category)
                    }
                }
            } message: {
                Text("카테고리명을 수정하세요.")
            }
        }
    }
    
    private func addCategory() {
        guard !newCategoryName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "카테고리명을 입력해주세요."
            showingError = true
            return
        }
        
        viewModel.addCategory(name: newCategoryName.trimmingCharacters(in: .whitespaces))
        newCategoryName = ""
    }
    
    private func deleteCategories(at offsets: IndexSet) {
        viewModel.deleteCategory(at: offsets)
    }
    
    private func updateCategory(category: Category) {
        guard !editingCategoryName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "카테고리명을 입력해주세요."
            showingError = true
            return
        }
        
        viewModel.updateCategory(category: category, name: editingCategoryName.trimmingCharacters(in: .whitespaces))
        selectedCategory = nil
    }
}

struct CategoryRowView: View {
    let category: Category
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            // 아이콘
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.purple, Color.pink]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: "folder.fill")
                    .foregroundColor(.white)
                    .font(.title3)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(category.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    Label("ID: \(category.id)", systemImage: "number")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

