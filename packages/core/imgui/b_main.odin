package imgui

init :: proc() {
    init_style()
}

destroy :: proc() {

}

new_frame :: proc() {
    clear_inputs()
    clear_boxes()
}
