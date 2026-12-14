//
//  WriteReviewView.swift
//  Matcha
//

import PhotosUI
import SwiftUI

struct WriteReviewView: View {
    let onDone: () -> Void

    @State private var viewModel: WriteReviewViewModel
    @State private var photo: Image?
    @State private var earnedLeaves: Int?
    @State private var isPickingPhoto = false
    @ScaledMetric(relativeTo: .body) private var editorHeight = 110.0
    @ScaledMetric(relativeTo: .body) private var photoSize = 96.0

    private let restaurantName: String
    private let placeholder = Text(
        "The margherita was perfect. Tiny place, book ahead.",
        comment: "Write a review: example text shown in the empty review field"
    )
    private let photoTitle = Text("Photo", comment: "Write a review: button that adds a photo")

    init(restaurantID: Restaurant.ID, onDone: @escaping () -> Void) {
        self.onDone = onDone
        _viewModel = State(initialValue: WriteReviewViewModel(restaurantID: restaurantID))
        restaurantName = RestaurantService().restaurant(id: restaurantID)?.name ?? ""
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("How was \(restaurantName)?", comment: "Write a review: title; the value is the restaurant name")
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                    .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: 8) {
                    StarRating(rating: $viewModel.rating)
                    if let label = viewModel.ratingLabel {
                        Text(label)
                            .font(.matchaButton)
                            .foregroundStyle(.v2ButterText)
                    }
                }

                Text("What stood out?", comment: "Write a review: heading above the tag chips")
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                    .accessibilityAddTraits(.isHeader)
                FlowLayout {
                    ForEach(ReviewTag.allCases, id: \.self) { tag in
                        ChipButton(title: tag.title, isSelected: viewModel.tags.contains(tag)) {
                            viewModel.toggle(tag)
                        }
                    }
                }

                TextEditor(text: $viewModel.text)
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text)
                    .scrollContentBackground(.hidden)
                    .padding(12)
                    .frame(minHeight: editorHeight)
                    .background(alignment: .topLeading) {
                        if viewModel.text.isEmpty {
                            placeholder
                                .font(.matchaBody)
                                .foregroundStyle(.v2Text3)
                                .padding(.horizontal, 17)
                                .padding(.vertical, 20)
                                .accessibilityHidden(true)
                        }
                    }
                    .background(.v2Subtle, in: .rect(cornerRadius: 16))
                    .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(.v2Line, lineWidth: 2) }
                    .accessibilityHint(placeholder)

                Button {
                    isPickingPhoto = true
                } label: {
                    Group {
                        if let photo {
                            photo
                                .resizable()
                                .scaledToFill()
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: "camera")
                                    .font(.matchaSection)
                                    .foregroundStyle(.v2Sky)
                                photoTitle
                                    .font(.matchaLabelSmall)
                                    .foregroundStyle(.v2SkyText)
                            }
                            .padding(8)
                        }
                    }
                    .frame(minWidth: photoSize, minHeight: photoSize)
                    .background(.v2Surface)
                    .clipShape(.rect(cornerRadius: 20))
                    .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(.v2Line, lineWidth: 2) }
                    .contentShape(.rect(cornerRadius: 20))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(photoTitle)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 24)
        }
        .background(.v2Bg)
        .safeAreaInset(edge: .bottom) {
            Button(action: post) {
                Text("Post review · +50 leaves", comment: "Write a review: primary button; the leaves a review earns")
            }
            .buttonStyle(.matchaPrimary)
            .disabled(!viewModel.canPost)
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, 12)
            .background(.v2Bg)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Review", comment: "Write a review: screen title")
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
            }
        }
        .photosPicker(isPresented: $isPickingPhoto, selection: $viewModel.photoItem, matching: .images)
        .task(id: viewModel.photoItem) {
            photo = try? await viewModel.photoItem?.loadTransferable(type: Image.self)
        }
        .fullScreenCover(isPresented: Binding { earnedLeaves != nil } set: { if !$0 { earnedLeaves = nil } }) {
            LeavesEarnedView(leaves: earnedLeaves ?? 0) {
                earnedLeaves = nil
                onDone()
            }
        }
    }

    private func post() {
        Task { earnedLeaves = await viewModel.post() }
    }
}

#Preview("Light") {
    NavigationStack {
        WriteReviewView(restaurantID: "forno-da-graca") {}
    }
}

#Preview("Dark") {
    NavigationStack {
        WriteReviewView(restaurantID: "forno-da-graca") {}
    }
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    NavigationStack {
        WriteReviewView(restaurantID: "forno-da-graca") {}
    }
    .dynamicTypeSize(.accessibility3)
}
