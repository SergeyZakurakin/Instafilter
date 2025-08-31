//
//  ContentView.swift
//  Instafilter
//
//  Created by Sergey Zakurakin on 8/28/25.
//

import CoreImage
import CoreImage.CIFilterBuiltins
import PhotosUI
import StoreKit
import SwiftUI

struct ContentView: View {
    
    @State private var processedImage: Image?
    @State private var filterIntensity = 0.5
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var currectFilter: CIFilter  = CIFilter.sepiaTone()
    @State private var showingFilters = false
    
    @AppStorage("FilterCount") var filtercount: Int = 0
    @Environment(\.requestReview) var requestReview
    
    let context = CIContext()
    
    var body: some View {
        
        NavigationStack {
            VStack {
                Spacer()
                
                PhotosPicker(selection: $selectedItem) {
                    if let processedImage {
                        processedImage
                            .resizable()
                            .scaledToFit()
                    } else {
                        ContentUnavailableView("No Picture", systemImage: "photo.badge.plus", description: Text("Tap to import the photo"))
                    }
                }
                .buttonStyle(.plain)
                .onChange(of: selectedItem, loadImage)
                    
                
                Spacer()
                
                HStack {
                    Text("Intensity")
                    Slider(value: $filterIntensity)
                        .onChange(of: filterIntensity, applyProcessing)
                }
                
                Button("Change Filter") {
                    changefilter()
                    
                }
                Spacer()
                
                if let processedImage {
                    ShareLink(item: processedImage, preview: SharePreview("Instafilter Image", image: processedImage))
                }
                
            }
        }
        .padding([.horizontal, .bottom])
        .navigationTitle("Instafilter")
        .confirmationDialog("Selected filter", isPresented: $showingFilters) {
            Button("Crystollize") {setFilter(CIFilter.crystallize())}
            Button("Sepia") {setFilter(CIFilter.sepiaTone())}
            Button("Edges") {setFilter(CIFilter.edges())}
            Button("GaussianBlur") {setFilter(CIFilter.gaussianBlur())}
            Button("Pixellate") {setFilter(CIFilter.pixellate())}
            Button("Unsharp mask") {setFilter(CIFilter.unsharpMask())}
            Button("Vignette") {setFilter(CIFilter.vignette())}
            
            Button("Cancel", role: .cancel) {}
        }
    }
    
    
    func changefilter() {
        showingFilters = true
        
        
        
    }
    
    func loadImage() {
        Task {
            guard let imageData = try await selectedItem?.loadTransferable(type: Data.self) else { return }
            guard let inputImage = UIImage(data: imageData) else { return }
            
            let beginImage = CIImage(image: inputImage)
            currectFilter.setValue(beginImage, forKey: kCIInputImageKey)
            applyProcessing()
        }
    }
    
    func applyProcessing() {
        let inputKeys = currectFilter.inputKeys
        
        if inputKeys.contains(kCIInputIntensityKey) {
            currectFilter.setValue(filterIntensity, forKey: kCIInputIntensityKey)
        }
        if inputKeys.contains(kCIInputRadiusKey) {
            currectFilter.setValue(filterIntensity * 200, forKey: kCIInputRadiusKey)
        }
        if inputKeys.contains(kCIInputScaleKey) {
            currectFilter.setValue(filterIntensity * 10, forKey: kCIInputScaleKey)
        }

        
        guard let outputImage = currectFilter.outputImage else { return }
        guard let cgImage = context.createCGImage(outputImage, from: outputImage.extent) else { return }
        
        let uiImage = UIImage(cgImage: cgImage)
        processedImage = Image(uiImage: uiImage)
        
    }
    
 
    @MainActor func setFilter(_ filter: CIFilter) {
        currectFilter = filter
        loadImage()
        
        filtercount += 1
        
        if filtercount >= 20{
            requestReview()
        }
    }
}

#Preview {
    ContentView()
}
